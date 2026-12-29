; Row IDs start at 100. Zig keeps the source index for each filtered row.
macro crud
    defmethod '->changeContact(ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;', ACC_PUBLIC or ACC_NATIVE
    defmethod '->contactRow(I)Ljava/lang/String;', ACC_PUBLIC or ACC_NATIVE
    defmethod '->contactName(Z)Ljava/lang/String;', ACC_PUBLIC or ACC_NATIVE
    defmethod '->selectedRow()I', ACC_PUBLIC or ACC_NATIVE
    defmethod '->canAdd()Z', ACC_PUBLIC or ACC_NATIVE

    method '->contactsScreen()V', ACC_PUBLIC, locals 5
        const_string v0, 'Contacts'
        invoke_virtual android.app.Activity.setTitle.CharSequence, p0, v0
        const v0, 50
        const_string v1, 'Filter by surname'
        invoke_virtual '->field(ILjava/lang/String;)Landroid/widget/EditText;', p0, v0, v1
        move_result_object v4
        const v0, 51
        const_string v1, 'First name'
        invoke_virtual '->field(ILjava/lang/String;)Landroid/widget/EditText;', p0, v0, v1
        const v0, 52
        const_string v1, 'Surname'
        invoke_virtual '->field(ILjava/lang/String;)Landroid/widget/EditText;', p0, v0, v1
        new_instance v2, android.widget.LinearLayout
        invoke_direct android.widget.LinearLayout.new.Context, v2, p0
        const_4 v0, 0
        invoke_virtual '->attach(Landroid/view/View;I)V', p0, v2, v0
        const v0, 53
        const_string v1, 'Add'
        invoke_virtual '->contactButton(Landroid/widget/LinearLayout;ILjava/lang/String;)V', p0, v2, v0, v1
        const v0, 54
        const_string v1, 'Update'
        invoke_virtual '->contactButton(Landroid/widget/LinearLayout;ILjava/lang/String;)V', p0, v2, v0, v1
        const v0, 55
        const_string v1, 'Delete'
        invoke_virtual '->contactButton(Landroid/widget/LinearLayout;ILjava/lang/String;)V', p0, v2, v0, v1
        const v0, 56
        const_string v1, ''
        invoke_virtual '->label(ILjava/lang/String;)Landroid/widget/TextView;', p0, v0, v1
        new_instance v3, android.widget.LinearLayout
        invoke_direct android.widget.LinearLayout.new.Context, v3, p0
        const_4 v0, 1
        invoke_virtual android.widget.LinearLayout.setOrientation, v3, v0
        const v0, 57
        invoke_virtual '->attach(Landroid/view/View;I)V', p0, v3, v0
        invoke_virtual android.widget.TextView.addTextChangedListener, v4, p0
        const_4 v0, 0
        invoke_virtual '->contactsClick(I)V', p0, v0
        return_void
    end method

    method '->contactButton(Landroid/widget/LinearLayout;ILjava/lang/String;)V', ACC_PUBLIC, locals 5
        invoke_virtual '->button(ILjava/lang/String;)Landroid/widget/Button;', p0, p2, p3
        move_result_object v0
        new_instance v1, android.widget.LinearLayout.LayoutParams
        const_4 v2, 0
        const_4 v3, -2
        const_float v4, 1.0
        invoke_direct android.widget.LinearLayout.LayoutParams.new.int_int_float, v1, v2, v3, v4
        invoke_virtual android.view.ViewGroup.addView.View_LayoutParams, p1, v0, v1
        return_void
    end method

    method '->contactsClick(I)V', ACC_PUBLIC, locals 7
        const v0, 50
        invoke_virtual '->read(I)Ljava/lang/String;', p0, v0
        move_result_object v0
        const v1, 51
        invoke_virtual '->read(I)Ljava/lang/String;', p0, v1
        move_result_object v1
        const v2, 52
        invoke_virtual '->read(I)Ljava/lang/String;', p0, v2
        move_result_object v2
        invoke_virtual '->changeContact(ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;', p0, p1, v0, v1, v2
        move_result_object v0
        const v1, 56
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v1
        move_result_object v1
        invoke_virtual android.widget.TextView.setText.CharSequence, v1, v0
        const v0, 55
        if_lt p1, v0, .buttons
        const v0, 51
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v0
        move_result_object v0
        const_4 v1, 0
        invoke_virtual '->contactName(Z)Ljava/lang/String;', p0, v1
        move_result_object v1
        invoke_virtual android.widget.TextView.setText.CharSequence, v0, v1
        const v0, 52
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v0
        move_result_object v0
        const_4 v1, 1
        invoke_virtual '->contactName(Z)Ljava/lang/String;', p0, v1
        move_result_object v1
        invoke_virtual android.widget.TextView.setText.CharSequence, v0, v1
    .buttons:
        const v0, 53
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v0
        move_result_object v0
        invoke_virtual '->canAdd()Z', p0
        move_result v1
        invoke_virtual android.view.View.setEnabled, v0, v1
        invoke_virtual '->selectedRow()I', p0
        move_result v6
        const_4 v1, 0
        if_ltz v6, .enable
        const_4 v1, 1
    .enable:
        const v0, 54
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v0
        move_result_object v0
        invoke_virtual android.view.View.setEnabled, v0, v1
        const v0, 55
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v0
        move_result_object v0
        invoke_virtual android.view.View.setEnabled, v0, v1
        const v0, 57
        invoke_virtual android.app.Activity.findViewById, p0, v0
        move_result_object v0
        check_cast v0, android.widget.LinearLayout
        invoke_virtual android.view.ViewGroup.removeAllViews, v0
        const_4 v1, 0
    .row:
        invoke_virtual '->contactRow(I)Ljava/lang/String;', p0, v1
        move_result_object v2
        if_eqz v2, .done
        add_int_lit8 v3, v1, 100
        invoke_virtual '->item(Landroid/widget/LinearLayout;ILjava/lang/String;)Landroid/widget/TextView;', p0, v0, v3, v2
        move_result_object v4
        if_ne v1, v6, .next
        const v5, $ff00695c
        invoke_virtual android.widget.TextView.setTextColor.int, v4, v5
    .next:
        add_int_lit8 v1, v1, 1
        goto .row
    .done:
        return_void
    end method
end macro
