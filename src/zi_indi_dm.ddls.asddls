@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Venta individual'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_INDI_DM
  as select from zdm_ventaindi
  association to parent ZI_TOTAL_DM as _inditotot
      on $projection.cc_vendedor = _inditotot.cc_vendedor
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
      _inditotot


      //    _association_name // Make association public
}
