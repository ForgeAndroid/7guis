macro temperature
    deffield '->converting:Z', ACC_PRIVATE

    method '->temperatureScreen()V', ACC_PUBLIC, locals 4
        const_string v0, 'Temperature converter'
        invoke_virtual android.app.Activity.setTitle.CharSequence, p0, v0
        const v0, 20
        const_string v1, 'Celsius'
        const_string v2, '0'
        invoke_virtual '->degrees(ILjava/lang/String;Ljava/lang/String;)V', p0, v0, v1, v2
        const v0, 21
        const_string v1, 'Fahrenheit'
        const_string v2, '32'
        invoke_virtual '->degrees(ILjava/lang/String;Ljava/lang/String;)V', p0, v0, v1, v2
        return_void
    end method

    method '->degrees(ILjava/lang/String;Ljava/lang/String;)V', ACC_PUBLIC, locals 2
        const_4 v0, 0
        invoke_virtual '->label(ILjava/lang/String;)Landroid/widget/TextView;', p0, v0, p2
        invoke_virtual '->field(ILjava/lang/String;)Landroid/widget/EditText;', p0, p1, p2
        move_result_object v0
        const v1, $3002
        invoke_virtual android.widget.TextView.setInputType, v0, v1
        invoke_virtual android.widget.TextView.setText.CharSequence, v0, p3
        invoke_virtual android.widget.TextView.addTextChangedListener, v0, p0
        return_void
    end method

    ; Ignore partial input such as a lone minus sign. The numeric keyboard
    ; can produce a comma in locales that use it as the decimal separator.
    method '->convert()V', ACC_PUBLIC, locals 9
        iget_boolean v0, p0, '->converting:Z'
        if_nez v0, .done
        const v0, 20
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v0
        move_result_object v2
        invoke_virtual android.view.View.hasFocus, v2
        move_result v2
        if_nez v2, .read
        const v0, 21
    .read:
        invoke_virtual '->read(I)Ljava/lang/String;', p0, v0
        move_result_object v0
        const v3, 44
        const v4, 46
        invoke_virtual java.lang.String.replace.char_char, v0, v3, v4
        move_result_object v0
        const_string v3, '[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)'
        invoke_virtual java.lang.String.matches, v0, v3
        move_result v3
        if_eqz v3, .done
        invoke_static java.lang.Double.parseDouble, v0
        move_result_wide v3
        const v0, 32
        int_to_double v5, v0
        const v0, 9
        int_to_double v7, v0
        const_4 v1, 5
        int_to_double v0, v1
        div_double v7, v7, v0
        if_eqz v2, .toCelsius
        mul_double v3, v3, v7
        add_double v3, v3, v5
        goto .format
    .toCelsius:
        sub_double v3, v3, v5
        div_double v3, v3, v7
    .format:
        sget_object v0, java.util.Locale.US
        invoke_static java.text.DecimalFormatSymbols.getInstance.Locale, v0
        move_result_object v0
        const_string v5, '0.##'
        new_instance v6, java.text.DecimalFormat
        invoke_direct java.text.DecimalFormat.new.String_DecimalFormatSymbols, v6, v5, v0
        invoke_virtual java.text.NumberFormat.format.double, v6, v3, v4
        move_result_object v0
        const v1, 21
        if_nez v2, .write
        const v1, 20
    .write:
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v1
        move_result_object v1
        const_4 v2, 1
        iput_boolean v2, p0, '->converting:Z'
        invoke_virtual android.widget.TextView.setText.CharSequence, v1, v0
        const_4 v2, 0
        iput_boolean v2, p0, '->converting:Z'
    .done:
        return_void
    end method
end macro
