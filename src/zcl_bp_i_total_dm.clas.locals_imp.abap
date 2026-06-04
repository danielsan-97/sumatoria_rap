CLASS lhc_ZI_TOTAL_DM DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zi_total_dm RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_total_dm RESULT result.

    METHODS clacularpreciototal FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_indi_dm~clacularpreciototal.

ENDCLASS.

CLASS lhc_ZI_TOTAL_DM IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD clacularPrecioTotal.

    IF NOT keys IS INITIAL. "Validar que no este vacio para realizar operaciones"

      READ ENTITIES OF zi_total_dm IN LOCAL MODE
          ENTITY zi_total_dm
          FROM VALUE #( FOR ls_padre IN keys (
                            cc_vendedor = ls_padre-cc_vendedor
                            %is_draft = ls_padre-%is_draft ) ) RESULT DATA(lt_padre_read). "Traemos las llave de padre

      READ ENTITIES OF zi_total_dm IN LOCAL MODE
        ENTITY zi_total_dm BY \_totoindi
        FIELDS ( venta moneda )
        WITH VALUE  #( FOR ls_pd IN lt_padre_read (
                                %tky = ls_pd-%tky ) ) RESULT DATA(lt_hija_total). " Leemos hijos usando las llaves del padre encontradas

      "Hacemos la sumatoria de las monedas.......................................................................................................

      "Iteramos en la tabla hija los datos a ser sumados
      LOOP AT lt_hija_total INTO DATA(ls_sumatoria_hija) GROUP BY ls_sumatoria_hija-cc_vendedor INTO DATA(lv_llave_padre).

        ASSIGN lt_padre_read[ KEY entity COMPONENTS cc_vendedor = lv_llave_padre ] TO FIELD-SYMBOL(<lfs_algo>). "mirar que hace

        LOOP AT GROUP lv_llave_padre INTO DATA(ls_sumas_grupo)

            "Segunda agrupacion por monedas, es decir, suma todos los valores con la misma moneda, despues suma entre monedas
            GROUP BY ls_sumas_grupo-moneda INTO DATA(lv_currency).

*          DATA(lv_suma_porfin_total) = 0. "tratamos de declararlo en linea pero no deja usar la variable al usarla en la clase para conversion

          DATA lv_suma_porfin_total TYPE /dmo/total_price.
          DATA lv_conversion TYPE /dmo/total_price.

          "Iteracion sobre cada una de las monedas........................................................................................
          LOOP AT GROUP lv_currency INTO DATA(ls_moneda).

*            lv_suma_porfin_total = lv_suma_porfin_total + ls_moneda-venta.
            lv_suma_porfin_total += ls_moneda-venta.

          ENDLOOP.

          IF lv_currency EQ 'COP'. "<lfs_algo>-moneda."verificar que sean la misma moneda

*          <lfs_algo>-venta =  <lfs_algo>-venta + lv_suma_porfin_total.
            <lfs_algo>-venta +=  lv_suma_porfin_total.

          ELSE. "sino es l amisma moneda se debe hacer conversion de monedas

            /dmo/cl_flight_amdp=>convert_currency( "usamos clase estandarque permite hacer comversiones
              EXPORTING
                iv_amount               = lv_suma_porfin_total
                iv_currency_code_source = lv_currency
                iv_currency_code_target =  'COP' "<lfs_algo>-moneda
                iv_exchange_rate_date   = cl_abap_context_info=>get_system_date(  )
              IMPORTING
                ev_amount               =   lv_conversion ).           "DATA(lv_convertido) ).    "llega el valor convertido

            <lfs_algo>-venta +=  lv_suma_porfin_total.

          ENDIF.

        ENDLOOP.

      ENDLOOP.

*     Pruebas para conversion..............................................................

      DATA: lv_suma_porfin_totall TYPE /dmo/total_price, "p LENGTH 16 DECIMALS 2, " Monto original
            lv_currency1          TYPE waers,                  " Moneda origen
            lv_conversion1        TYPE /dmo/total_price, "p LENGTH 16 DECIMALS 2, " Monto destino
            lv_target_currency    TYPE waers VALUE 'COP'.      " Moneda destino

      DATA(lv_fecha) = cl_abap_context_info=>get_system_date( ).

      lv_suma_porfin_totall = '100.00'.
      lv_currency1 = 'USD'.

      " Llamada al método estándar AMDP
      /dmo/cl_flight_amdp=>convert_currency(
        EXPORTING
          iv_amount              = lv_suma_porfin_totall
          iv_currency_code_source = lv_currency1
          iv_currency_code_target = lv_target_currency
          iv_exchange_rate_date  = lv_fecha "cl_abap_context_info=>get_system_date( )
        IMPORTING
          ev_amount              = lv_conversion1

      ).




*      DATA lv_suma_porfin_total TYPE /dmo/total_price.
*
*      LOOP AT lt_hija_total  ASSIGNING FIELD-SYMBOL(<ls_child>).  "INTO DATA(ls_child).
*
*        /dmo/cl_flight_amdp=>convert_currency(
*            EXPORTING
*            iv_amount = <ls_child>-venta
*            iv_currency_code_source = <ls_child>-moneda
*            iv_currency_code_target = 'COP' "<ls_travel>-CurrencyCode
*            iv_exchange_rate_date = cl_abap_context_info=>get_system_date( )
*            IMPORTING
*            ev_amount =  DATA(lv_convertido) )."lv_conv_price
*      ENDLOOP.


*     Final pruebas conversion.............................................................

      "Aqui hacemos la modificacion de la entidad padre con el valor total

      READ ENTITIES OF zi_total_dm IN LOCAL MODE
          ENTITY zi_indi_dm
          ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_hijastra). "Traemos la fila que se modfico en la hija

      DATA lt_conversion TYPE TABLE  FOR UPDATE zi_total_dm\\zi_total_dm. "Tabla para mapear datos de la hija hacia el padre

      LOOP AT lt_hijastra INTO DATA(ls_mapa). "Mapeamos la llave de la hija a una tabla padre para usarla en el modify
        APPEND VALUE #(
          cc_vendedor = ls_mapa-cc_vendedor
          %is_draft = ls_mapa-%is_draft ) TO lt_conversion.
      ENDLOOP.

      MODIFY ENTITIES OF zi_total_dm IN LOCAL MODE
             ENTITY zi_total_dm
             UPDATE FIELDS ( venta )
             WITH VALUE #( FOR ls_actual IN lt_conversion (
                                  %tky = ls_actual-%tky
                                 venta =  lv_suma_porfin_total
                                 %control-venta = if_abap_behv=>mk-on
                                  ) ) REPORTED DATA(lt_rported_upd)
                                      FAILED DATA(lt_fail_upd).

    ENDIF.

  ENDMETHOD.

ENDCLASS.
