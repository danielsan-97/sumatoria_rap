@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption Venta Inidividual'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_INDI_DM as projection on ZI_INDI_DM
{
    key cc_vendedor,
    key id_cliente,
    @Semantics.amount.currencyCode: 'moneda'
    venta,
    moneda,
    created_by,
    created_at,
    last_changed_by,
    last_change_at,
    /* Associations */
    _inditotot: redirected to parent ZC_TOTAL_DM
}
