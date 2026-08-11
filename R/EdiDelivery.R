
#' 清空rds_edi_DESADV_input
#'
#' @param token

#' @param dms_token
#'
#' @return 无返回值
#' @export
#'
#' @examples
#' EdiDelivery_input_delete()
EdiDelivery_input_delete<- function(erp_token) {

  sql=paste0("truncate table rds_t_edi_DESADV_input ")

  res=tsda::sql_delete2(token = erp_token,sql_str =sql )
  return(res)
}





#' 插入数据rds_edi_DESADV
#'
#' @param token

#' @param erp_token
#'
#' @return 无返回值
#' @export
#'
#' @examples
#' EdiDelivery_upload()
EdiDelivery_upload<- function(erp_token) {

  sql=paste0(" exec rds_proc_edi_DESADV ")

  res=tsda::sql_update2(token = erp_token,sql_str =sql )
  return(res)
}





#' 删除数据
#'
#' @param token

#' @param erp_token
#'
#' @param FDeliveryNoteNumber
#'
#' @return 无返回值
#' @export
#'
#' @examples
#' EdiDelivery_delete()
EdiDelivery_delete<- function(erp_token,FDeliveryNoteNumber) {

  sql=paste0(" exec rds_edi_DESADV_delete '",FDeliveryNoteNumber,"'   ")

  res=tsda::sql_select2(token = erp_token,sql =sql )
  return(res)
}


#' 查询数据
#'
#' @param token

#' @param erp_token
#'
#' @param FDeliveryNoteNumber
#'
#' @return 无返回值
#' @export
#'
#' @examples
#' EdiDelivery_view()
EdiDelivery_view<- function(erp_token,FDeliveryNoteNumber) {

  sql=paste0(" exec rds_edi_DESADV_view '",FDeliveryNoteNumber,"'   ")

  res=tsda::sql_select2(token = erp_token,sql =sql )
  return(res)
}


