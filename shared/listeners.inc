macro listeners

    method '->onClick(Landroid/view/View;)V', ACC_PUBLIC, locals 3
        invoke_virtual android.view.View.getId, p1
        move_result v0
        iget v1, p0, '->screen:I'
        if_nez v1, .task
        new_instance v1, android.content.Intent
        const_class v2, Main
        invoke_direct android.content.Intent.new.Context_Class, v1, p0, v2
        const_string v2, 'task'
        invoke_virtual android.content.Intent.putExtra.String_int, v1, v2, v0
        invoke_virtual android.app.Activity.startActivity.Intent, p0, v1
        return_void
    .task:
        const_4 v2, 1
        if_ne v1, v2, .flight
        invoke_virtual '->increment()V', p0
        return_void
    .flight:
        const_4 v2, 3
        if_ne v1, v2, .timer
        invoke_virtual '->flightClick(I)V', p0, v0
        return_void
    .timer:
        const_4 v2, 4
        if_ne v1, v2, .contacts
        invoke_virtual '->resetClock()V', p0
        return_void
    .contacts:
        const_4 v2, 5
        if_ne v1, v2, .done
        invoke_virtual '->contactsClick(I)V', p0, v0
        return_void
    .done:
        return_void
    end method

    method '->afterTextChanged(Landroid/text/Editable;)V', ACC_PUBLIC, locals 2
        iget v0, p0, '->screen:I'
        const_4 v1, 2
        if_ne v0, v1, .flight
        invoke_virtual '->convert()V', p0
        return_void
    .flight:
        const_4 v1, 3
        if_ne v0, v1, .contacts
        const_4 v1, 0
        invoke_virtual '->validateFlight(Z)V', p0, v1
        return_void
    .contacts:
        const_4 v1, 5
        if_ne v0, v1, .done
        const v1, 50
        invoke_virtual '->contactsClick(I)V', p0, v1
        return_void
    .done:
        return_void
    end method
    method '->beforeTextChanged(Ljava/lang/CharSequence;III)V', ACC_PUBLIC, locals 0
        return_void
    end method
    method '->onTextChanged(Ljava/lang/CharSequence;III)V', ACC_PUBLIC, locals 0
        return_void
    end method
    method '->onStartTrackingTouch(Landroid/widget/SeekBar;)V', ACC_PUBLIC, locals 0
        return_void
    end method
    method '->onProgressChanged(Landroid/widget/SeekBar;IZ)V', ACC_PUBLIC, locals 2
        if_eqz p3, .done
        invoke_virtual '->run()V', p0
    .done:
        return_void
    end method
    method '->onStopTrackingTouch(Landroid/widget/SeekBar;)V', ACC_PUBLIC, locals 2
        return_void
    end method
end macro
