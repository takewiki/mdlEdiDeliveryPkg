
alter PROCEDURE rds_edi_DESADV_delete
    @FDeliveryNoteNumber NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    -- 内部变量
    DECLARE @Exists BIT = 0;
    DECLARE @HeaderCount INT = 0;
    DECLARE @PackageCount INT = 0;
    DECLARE @ItemCount INT = 0;
    DECLARE @ResultMsg NVARCHAR(500);

    -- 参数校验
    IF @FDeliveryNoteNumber IS NULL OR @FDeliveryNoteNumber = ''
    BEGIN
        RAISERROR('DeliveryNoteNumber 不能为空。', 16, 1);
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 检查单据是否存在
        IF NOT EXISTS (SELECT 1 FROM rds_edi_DESADVHeader WHERE DeliveryNoteNumber = @FDeliveryNoteNumber)
        BEGIN
            COMMIT TRANSACTION;
            SET @ResultMsg = '单据 ' + @FDeliveryNoteNumber + ' 不存在，无需删除。';
            SELECT @ResultMsg AS [Message];
            RETURN;
        END

        SET @Exists = 1;

        -- 收集待删除的ID
        DECLARE @HeaderIds TABLE (Id INT PRIMARY KEY);
        DECLARE @PackageIds TABLE (Id INT PRIMARY KEY);

        INSERT INTO @HeaderIds (Id)
        SELECT Id FROM rds_edi_DESADVHeader
        WHERE DeliveryNoteNumber = @FDeliveryNoteNumber;

        INSERT INTO @PackageIds (Id)
        SELECT Id FROM rds_edi_DESADVPackage
        WHERE DESADVHeaderId IN (SELECT Id FROM @HeaderIds);

        -- 备份明细
        INSERT INTO rds_edi_DESADVItem_delete_bak
        SELECT a.*, GETDATE()
        FROM rds_edi_DESADVItem a
        WHERE a.DESADVPackageId IN (SELECT Id FROM @PackageIds);

        -- 备份包裹
        INSERT INTO rds_edi_DESADVPackage_delete_bak
        SELECT a.*, GETDATE()
        FROM rds_edi_DESADVPackage a
        WHERE a.Id IN (SELECT Id FROM @PackageIds);

        -- 备份表头
        INSERT INTO rds_edi_DESADVHeader_delete_bak
        SELECT *, GETDATE()
        FROM rds_edi_DESADVHeader
        WHERE Id IN (SELECT Id FROM @HeaderIds);

        -- 删除明细
        DELETE FROM rds_edi_DESADVItem
        WHERE DESADVPackageId IN (SELECT Id FROM @PackageIds);
        SET @ItemCount = @@ROWCOUNT;

        -- 删除包裹
        DELETE FROM rds_edi_DESADVPackage
        WHERE Id IN (SELECT Id FROM @PackageIds);
        SET @PackageCount = @@ROWCOUNT;

        -- 删除表头
        DELETE FROM rds_edi_DESADVHeader
        WHERE Id IN (SELECT Id FROM @HeaderIds);
        SET @HeaderCount = @@ROWCOUNT;

        COMMIT TRANSACTION;

        -- 组装返回信息
        SET @ResultMsg = '单据 ' + @FDeliveryNoteNumber + ' 存在，共删除表头 '
                         + CAST(@HeaderCount AS NVARCHAR) + ' 条、包裹 '
                         + CAST(@PackageCount AS NVARCHAR) + ' 条、明细 '
                         + CAST(@ItemCount AS NVARCHAR) + ' 条。';
        SELECT @ResultMsg AS [Message];

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- 错误时返回错误信息（也可用 RAISERROR）
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        SET @ResultMsg = '操作失败：' + @ErrMsg;
        SELECT @ResultMsg AS [Message];
    END CATCH
END
