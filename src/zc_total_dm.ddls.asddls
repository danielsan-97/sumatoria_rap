@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption Venta Total'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_TOTAL_DM
  provider contract transactional_query as projection on ZI_TOTAL_DM
{
    key cc_vendedor,
    @Semantics.amount.currencyCode: 'moneda'
    venta,
    moneda,
    created_by,
    created_at,
    last_changed_by,
    last_change_at,
    /* Associations */
    _totoindi: redirected to composition child ZC_INDI_DM
}
