; The forms share a vertical LinearLayout and the platform Material theme.
macro widgets
    method '->dp(I)I', ACC_PUBLIC, locals 2
        invoke_virtual android.content.Context.getResources, p0
        move_result_object v0
        invoke_virtual android.content.res.Resources.getDisplayMetrics, v0
        move_result_object v0
        iget v0, v0, android.util.DisplayMetrics.density
        int_to_float v1, p1
        mul_float v1, v1, v0
        invoke_static java.lang.Math.round.float, v1
        move_result v0
        return v0
    end method

    method '->page()V', ACC_PUBLIC, locals 4
        new_instance v0, android.widget.ScrollView
        invoke_direct android.widget.ScrollView.new.Context, v0, p0
        new_instance v1, android.widget.LinearLayout
        invoke_direct android.widget.LinearLayout.new.Context, v1, p0
        const_4 v2, 1
        invoke_virtual android.widget.LinearLayout.setOrientation, v1, v2
        iput_object v1, p0, '->root:Landroid/widget/LinearLayout;'
        iget v2, p0, '->screen:I'
        if_eqz v2, .attach
        const v2, 16
        invoke_virtual '->dp(I)I', p0, v2
        move_result v2
        invoke_virtual android.view.View.setPadding, v1, v2, v2, v2, v2
    .attach:
        const_4 v2, -1
        const_4 v3, -2
        invoke_virtual android.view.ViewGroup.addView.View_int_int, v0, v1, v2, v3
        invoke_virtual android.app.Activity.setContentView.View, p0, v0
        return_void
    end method

    method '->attach(Landroid/view/View;I)V', ACC_PUBLIC, locals 3
        if_eqz p2, .append
        invoke_virtual android.view.View.setId, p1, p2
    .append:
        iget_object v0, p0, '->root:Landroid/widget/LinearLayout;'
        const_4 v1, -1
        const_4 v2, -2
        invoke_virtual android.view.ViewGroup.addView.View_int_int, v0, p1, v1, v2
        return_void
    end method

    method '->label(ILjava/lang/String;)Landroid/widget/TextView;', ACC_PUBLIC, locals 1
        new_instance v0, android.widget.TextView
        invoke_direct android.widget.TextView.new.Context, v0, p0
        invoke_virtual android.widget.TextView.setText.CharSequence, v0, p2
        invoke_virtual '->attach(Landroid/view/View;I)V', p0, v0, p1
        return_object v0
    end method

    method '->section(Ljava/lang/String;)V', ACC_PUBLIC, locals 4
        const_4 v0, 0
        invoke_virtual '->label(ILjava/lang/String;)Landroid/widget/TextView;', p0, v0, p1
        move_result_object v1
        const v2, 16
        invoke_virtual '->dp(I)I', p0, v2
        move_result v2
        const_4 v3, 4
        invoke_virtual '->dp(I)I', p0, v3
        move_result v3
        invoke_virtual android.view.View.setPadding, v1, v2, v2, v2, v3
        const v2, $ff00695c
        invoke_virtual android.widget.TextView.setTextColor.int, v1, v2
        const_4 v2, 1
        invoke_virtual android.view.View.setAccessibilityHeading, v1, v2
        return_void
    end method

    method '->item(Landroid/widget/LinearLayout;ILjava/lang/String;)Landroid/widget/TextView;', ACC_PUBLIC, locals 5
        const v0, android.R.layout.simple_list_item_1.value
        const_4 v1, 0
        invoke_static android.view.View.inflate, p0, v0, v1
        move_result_object v0
        check_cast v0, android.widget.TextView
        invoke_virtual android.widget.TextView.setText.CharSequence, v0, p3
        invoke_virtual android.content.Context.getTheme, p0
        move_result_object v1
        new_instance v2, android.util.TypedValue
        invoke_direct android.util.TypedValue.new, v2
        const v3, android.R.attr.selectableItemBackground.value
        const_4 v4, 1
        invoke_virtual android.content.res.Resources.Theme.resolveAttribute, v1, v3, v2, v4
        iget v3, v2, android.util.TypedValue.resourceId
        invoke_virtual android.view.View.setBackgroundResource, v0, v3
        invoke_virtual android.view.View.setFocusable.boolean, v0, v4
        invoke_virtual android.view.View.setOnClickListener, v0, p0
        invoke_virtual android.view.View.setId, v0, p2
        const_4 v1, -1
        const_4 v2, -2
        invoke_virtual android.view.ViewGroup.addView.View_int_int, p1, v0, v1, v2
        return_object v0
    end method

    method '->button(ILjava/lang/String;)Landroid/widget/Button;', ACC_PUBLIC, locals 3
        new_instance v0, android.widget.Button
        const_4 v1, 0
        const v2, android.R.attr.buttonBarButtonStyle.value
        invoke_direct android.widget.Button.new.Context_AttributeSet_int, v0, p0, v1, v2
        invoke_virtual android.widget.TextView.setText.CharSequence, v0, p2
        invoke_virtual android.view.View.setOnClickListener, v0, p0
        invoke_virtual android.view.View.setId, v0, p1
        return_object v0
    end method

    method '->actionButton(ILjava/lang/String;)V', ACC_PUBLIC, locals 1
        invoke_virtual '->button(ILjava/lang/String;)Landroid/widget/Button;', p0, p1, p2
        move_result_object v0
        invoke_virtual '->attach(Landroid/view/View;I)V', p0, v0, p1
        return_void
    end method

    method '->field(ILjava/lang/String;)Landroid/widget/EditText;', ACC_PUBLIC, locals 5
        new_instance v0, android.widget.EditText
        invoke_direct android.widget.EditText.new.Context, v0, p0
        invoke_virtual android.widget.TextView.setSingleLine.none, v0
        invoke_virtual android.widget.TextView.setHint.CharSequence, v0, p2
        const_4 v1, 1
        new_array v2, v1, '[Landroid/text/InputFilter;'
        new_instance v3, android.text.InputFilter.LengthFilter
        const v4, 42
        invoke_direct android.text.InputFilter.LengthFilter.new, v3, v4
        const_4 v4, 0
        aput_object v3, v2, v4
        invoke_virtual android.widget.TextView.setFilters, v0, v2
        invoke_virtual '->attach(Landroid/view/View;I)V', p0, v0, p1
        return_object v0
    end method

    method '->text(I)Landroid/widget/TextView;', ACC_PUBLIC, locals 1
        invoke_virtual android.app.Activity.findViewById, p0, p1
        move_result_object v0
        check_cast v0, android.widget.TextView
        return_object v0
    end method

    method '->read(I)Ljava/lang/String;', ACC_PUBLIC, locals 1
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, p1
        move_result_object v0
        invoke_virtual android.widget.TextView.getText, v0
        move_result_object v0
        invoke_virtual java.lang.Object.toString, v0
        move_result_object v0
        return_object v0
    end method
end macro
