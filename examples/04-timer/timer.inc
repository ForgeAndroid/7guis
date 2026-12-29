; Android owns callback scheduling. Zig advances the clock and formats time.
macro timer
    defmethod '->tick(IZ)I', ACC_PUBLIC or ACC_NATIVE
    defmethod '->elapsedText(I)Ljava/lang/String;', ACC_PUBLIC or ACC_NATIVE
    defmethod '->durationText(I)Ljava/lang/String;', ACC_PUBLIC or ACC_NATIVE

    method '->timerScreen()V', ACC_PUBLIC, locals 4
        const_string v0, 'Timer'
        invoke_virtual android.app.Activity.setTitle.CharSequence, p0, v0
        const v0, 40
        const_string v1, '0.0 s'
        invoke_virtual '->label(ILjava/lang/String;)Landroid/widget/TextView;', p0, v0, v1
        move_result_object v0
        const_float v1, 42.0
        invoke_virtual android.widget.TextView.setTextSize.float, v0, v1
        const v1, $ff00695c
        invoke_virtual android.widget.TextView.setTextColor.int, v0, v1
        new_instance v0, android.widget.ProgressBar
        const_4 v1, 0
        const v2, android.R.attr.progressBarStyleHorizontal.value
        invoke_direct android.widget.ProgressBar.new.Context_AttributeSet_int, v0, p0, v1, v2
        const v1, 41
        invoke_virtual '->attach(Landroid/view/View;I)V', p0, v0, v1
        const v0, 42
        const_string v1, ''
        invoke_virtual '->label(ILjava/lang/String;)Landroid/widget/TextView;', p0, v0, v1
        new_instance v0, android.widget.SeekBar
        invoke_direct android.widget.SeekBar.new.Context, v0, p0
        const v1, 60
        invoke_virtual android.widget.ProgressBar.setMax, v0, v1
        const v1, 15
        invoke_virtual android.widget.ProgressBar.setProgress.int, v0, v1
        invoke_virtual android.widget.SeekBar.setOnSeekBarChangeListener, v0, p0
        const v2, 43
        invoke_virtual '->attach(Landroid/view/View;I)V', p0, v0, v2
        const v2, 44
        const_string v3, 'Reset'
        invoke_virtual '->actionButton(ILjava/lang/String;)V', p0, v2, v3
        const_4 v2, 1
        invoke_virtual '->tick(IZ)I', p0, v1, v2
        return_void
    end method

    method '->resetClock()V', ACC_PUBLIC, locals 2
        invoke_virtual '->seconds()I', p0
        move_result v0
        const_4 v1, 1
        invoke_virtual '->tick(IZ)I', p0, v0, v1
        invoke_virtual '->run()V', p0
        return_void
    end method

    method '->seconds()I', ACC_PUBLIC, locals 1
        const v0, 43
        invoke_virtual android.app.Activity.findViewById, p0, v0
        move_result_object v0
        check_cast v0, android.widget.SeekBar
        invoke_virtual android.widget.ProgressBar.getProgress, v0
        move_result v0
        return v0
    end method

    method '->run()V', ACC_PUBLIC, locals 7
        const v0, 40
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v0
        move_result_object v0
        invoke_virtual android.view.View.removeCallbacks, v0, p0
        invoke_virtual '->seconds()I', p0
        move_result v1
        const_4 v2, 0
        invoke_virtual '->tick(IZ)I', p0, v1, v2
        move_result v2
        invoke_virtual '->elapsedText(I)Ljava/lang/String;', p0, v2
        move_result_object v3
        invoke_virtual android.widget.TextView.setText.CharSequence, v0, v3
        const v3, 42
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v3
        move_result_object v3
        invoke_virtual '->durationText(I)Ljava/lang/String;', p0, v1
        move_result_object v4
        invoke_virtual android.widget.TextView.setText.CharSequence, v3, v4
        const v3, 41
        invoke_virtual android.app.Activity.findViewById, p0, v3
        move_result_object v3
        check_cast v3, android.widget.ProgressBar
        const v4, 1000
        mul_int v4, v1, v4
        invoke_virtual android.widget.ProgressBar.setMax, v3, v4
        invoke_virtual android.widget.ProgressBar.setProgress.int, v3, v2
        if_ge v2, v4, .done
        const_wide v5, 50
        invoke_virtual android.view.View.postDelayed, v0, p0, v5, v6
    .done:
        return_void
    end method

    method '->onResume()V', ACC_PUBLIC, locals 2
        invoke_super android.app.Activity.onResume, p0
        iget v0, p0, '->screen:I'
        const_4 v1, 4
        if_ne v0, v1, .done
        invoke_virtual '->run()V', p0
    .done:
        return_void
    end method

    method '->onPause()V', ACC_PUBLIC, locals 2
        iget v0, p0, '->screen:I'
        const_4 v1, 4
        if_ne v0, v1, .done
        const v0, 40
        invoke_virtual '->text(I)Landroid/widget/TextView;', p0, v0
        move_result_object v0
        invoke_virtual android.view.View.removeCallbacks, v0, p0
    .done:
        invoke_super android.app.Activity.onPause, p0
        return_void
    end method
end macro
