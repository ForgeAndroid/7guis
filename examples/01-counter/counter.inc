; The current number belongs to this Activity. No native library is needed.
macro counter
    deffield '->count:I', ACC_PRIVATE

    method '->counterScreen()V', ACC_PUBLIC, locals 2
        const_string v0, 'Counter'
        invoke_virtual android.app.Activity.setTitle.CharSequence, p0, v0
        const v0, 10
        const_string v1, '0'
        invoke_virtual '->label(ILjava/lang/String;)Landroid/widget/TextView;', p0, v0, v1
        move_result_object v0
        const_float v1, 64.0
        invoke_virtual android.widget.TextView.setTextSize.float, v0, v1
        const v1, android.view.Gravity.CENTER.value
        invoke_virtual android.widget.TextView.setGravity, v0, v1
        const v1, $ff00695c
        invoke_virtual android.widget.TextView.setTextColor.int, v0, v1
        const v0, 11
        const_string v1, 'Count'
        invoke_virtual '->actionButton(ILjava/lang/String;)V', p0, v0, v1
        return_void
    end method

    method '->increment()V', ACC_PUBLIC, locals 2
        iget v0, p0, '->count:I'
        add_int_lit8 v0, v0, 1
        iput v0, p0, '->count:I'
        invoke_static java.lang.Integer.toString.int, v0
        move_result_object v0
        const v1, 10
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v1
        move_result_object v1
        invoke_virtual android.widget.TextView.setText.CharSequence, v1, v0
        return_void
    end method
end macro
