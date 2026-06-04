@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface Venta Total'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_TOTAL_DM
  as select from zdm_ventatotal
  composition [0..*] of ZI_INDI_DM as _totoindi
{
  key cc_vendedor,
      @Semantics.amount.currencyCode: 'moneda'
      venta,
      moneda,
      created_by,
      created_at,
      last_changed_by,
      last_change_at,
      _totoindi
}
