; Calendar, form state and events belong to the Activity. Zig converts
; dates and decides whether the selected itinerary is valid.
macro flight
    deffield '->dateField:I', ACC_PRIVATE
    defmethod '->dateKey(Ljava/lang/String;)I', ACC_PUBLIC or ACC_NATIVE
    defmethod '->dateLabel(III)Ljava/lang/String;', ACC_PUBLIC or ACC_NATIVE
    defmethod '->bookingError(Ljava/lang/String;Ljava/lang/String;Z)I', ACC_PUBLIC or ACC_NATIVE
    defmethod '->confirmation(Ljava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;', ACC_PUBLIC or ACC_NATIVE

    method '->checkBox(ILjava/lang/String;)V', ACC_PUBLIC, locals 1
        new_instance v0, android.widget.CheckBox
        invoke_direct android.widget.CheckBox.new.Context, v0, p0
        invoke_virtual android.widget.TextView.setText.CharSequence, v0, p2
        invoke_virtual android.view.View.setOnClickListener, v0, p0
        invoke_virtual '->attach(Landroid/view/View;I)V', p0, v0, p1
        return_void
    end method

    method '->checked(I)Z', ACC_PUBLIC, locals 1
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, p1
        move_result_object v0
        check_cast v0, android.widget.CheckBox
        invoke_virtual android.widget.CompoundButton.isChecked, v0
        move_result v0
        return v0
    end method

    method '->flightScreen()V', ACC_PUBLIC, locals 5
        const_string v0, 'Flight booker'
        invoke_virtual android.app.Activity.setTitle.CharSequence, p0, v0
        const v0, 30
        const_string v1, 'Round trip'
        invoke_virtual '->checkBox(ILjava/lang/String;)V', p0, v0, v1
        const_4 v0, 0
        invoke_virtual '->dateLabel(III)Ljava/lang/String;', p0, v0, v0, v0
        move_result_object v2
        const_string v1, 'Departure'
        invoke_virtual '->label(ILjava/lang/String;)Landroid/widget/TextView;', p0, v0, v1
        const v0, 31
        invoke_virtual '->field(ILjava/lang/String;)Landroid/widget/EditText;', p0, v0, v1
        move_result_object v3
        invoke_virtual android.widget.TextView.setText.CharSequence, v3, v2
        const v0, 36
        const_string v1, 'Return'
        invoke_virtual '->label(ILjava/lang/String;)Landroid/widget/TextView;', p0, v0, v1
        const v0, 32
        invoke_virtual '->field(ILjava/lang/String;)Landroid/widget/EditText;', p0, v0, v1
        move_result_object v4
        invoke_virtual android.widget.TextView.setText.CharSequence, v4, v2
        const v0, 35
        const_string v1, 'Type dates manually'
        invoke_virtual '->checkBox(ILjava/lang/String;)V', p0, v0, v1
        const v0, 33
        const_string v1, 'Book'
        invoke_virtual '->actionButton(ILjava/lang/String;)V', p0, v0, v1
        const v0, 34
        const_string v1, ''
        invoke_virtual '->label(ILjava/lang/String;)Landroid/widget/TextView;', p0, v0, v1
        invoke_virtual android.widget.TextView.addTextChangedListener, v3, p0
        invoke_virtual android.widget.TextView.addTextChangedListener, v4, p0
        const v0, 35
        invoke_virtual '->flightClick(I)V', p0, v0
        return_void
    end method

    method '->dateMode(IZ)V', ACC_PUBLIC, locals 6
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, p1
        move_result_object v0
        invoke_virtual android.view.View.setFocusableInTouchMode, v0, p2
        invoke_virtual android.view.View.setFocusable.boolean, v0, p2
        invoke_virtual android.widget.TextView.setCursorVisible, v0, p2
        invoke_virtual android.widget.TextView.setShowSoftInputOnFocus, v0, p2
        const_4 v1, 0
        const_4 v3, 0
        if_nez p2, .apply
        move_object v1, p0
        const v2, android.R.drawable.ic_menu_my_calendar.value
        invoke_virtual android.content.Context.getDrawable, p0, v2
        move_result_object v3
        if_eqz v3, .apply
        invoke_virtual android.graphics.drawable.Drawable.mutate, v3
        move_result_object v3
        const v2, $ff5b6266
        invoke_virtual android.graphics.drawable.Drawable.setTint, v3, v2
    .apply:
        invoke_virtual android.view.View.setOnClickListener, v0, v1
        const_4 v2, 0
        invoke_virtual android.widget.TextView.setCompoundDrawablesRelativeWithIntrinsicBounds.Drawable_Drawable_Drawable_Drawable, v0, v2, v2, v3, v2
        return_void
    end method

    method '->flightClick(I)V', ACC_PUBLIC, locals 7
        const v0, 31
        if_eq p1, v0, .pick
        const v0, 32
        if_eq p1, v0, .pick
        const v0, 35
        if_ne p1, v0, .validate
        invoke_virtual '->checked(I)Z', p0, v0
        move_result v1
        const v0, 31
        invoke_virtual '->dateMode(IZ)V', p0, v0, v1
        const v0, 32
        invoke_virtual '->dateMode(IZ)V', p0, v0, v1
    .validate:
        const_4 v1, 0
        const v0, 33
        if_ne p1, v0, .check
        const_4 v1, 1
    .check:
        invoke_virtual '->validateFlight(Z)V', p0, v1
        return_void
    .pick:
        iput p1, p0, '->dateField:I'
        invoke_virtual '->read(I)Ljava/lang/String;', p0, p1
        move_result_object v0
        invoke_virtual '->dateKey(Ljava/lang/String;)I', p0, v0
        move_result v6
        ; YYYYMMDD to Android's zero-based month and one-based day.
        rem_int_lit8 v5, v6, 100
        div_int_lit8 v6, v6, 100
        rem_int_lit8 v4, v6, 100
        add_int_lit8 v4, v4, -1
        div_int_lit8 v3, v6, 100
        new_instance v0, android.app.DatePickerDialog
        move_object v1, p0
        move_object v2, p0
        invoke_direct_range android.app.DatePickerDialog.new.Context_OnDateSetListener_int_int_int, v0, v5
        invoke_virtual android.app.Dialog.show, v0
        return_void
    end method

    method '->onDateSet(Landroid/widget/DatePicker;III)V', ACC_PUBLIC, locals 2
        iget v0, p0, '->dateField:I'
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v0
        move_result_object v0
        invoke_virtual '->dateLabel(III)Ljava/lang/String;', p0, p2, p3, p4
        move_result_object v1
        invoke_virtual android.widget.TextView.setText.CharSequence, v0, v1
        return_void
    end method

    method '->validateFlight(Z)V', ACC_PUBLIC, locals 8
        const v0, 30
        invoke_virtual '->checked(I)Z', p0, v0
        move_result v0
        const_4 v1, 0
        if_nez v0, .visibility
        const v1, 8
    .visibility:
        const v2, 36
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v2
        move_result_object v2
        invoke_virtual android.view.View.setVisibility, v2, v1
        const v2, 32
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v2
        move_result_object v3
        invoke_virtual android.view.View.setVisibility, v3, v1
        invoke_virtual '->read(I)Ljava/lang/String;', p0, v2
        move_result_object v2
        const v1, 31
        invoke_virtual '->read(I)Ljava/lang/String;', p0, v1
        move_result_object v1
        invoke_virtual '->bookingError(Ljava/lang/String;Ljava/lang/String;Z)I', p0, v1, v2, v0
        move_result v3
        const v4, 33
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v4
        move_result_object v4
        const v5, 34
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v5
        move_result_object v5
        const_4 v6, 0
        const v7, $ffb3261e
        if_eqz v3, .valid
        const_string v2, 'Enter a valid date as DD.MM.YYYY.'
        const_4 v1, 2
        if_ne v3, v1, .show
        const_string v2, 'Return cannot precede departure.'
        goto .show
    .valid:
        const_4 v6, 1
        const v7, $ff00695c
        if_eqz p1, .clear
        invoke_virtual '->confirmation(Ljava/lang/String;Ljava/lang/String;Z)Ljava/lang/String;', p0, v1, v2, v0
        move_result_object v2
        goto .show
    .clear:
        const_string v2, ''
    .show:
        invoke_virtual android.view.View.setEnabled, v4, v6
        invoke_virtual android.widget.TextView.setTextColor.int, v5, v7
        invoke_virtual android.widget.TextView.setText.CharSequence, v5, v2
        return_void
    end method
end macro
