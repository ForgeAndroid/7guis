; In the home list, v2 is the parent layout and v0/v1 are scratch.
macro sectionHeader caption
    const_string v0, caption
    invoke_virtual '->section(Ljava/lang/String;)V', p0, v0
end macro

macro taskRow number, caption
    const_4 v0, number
    const_string v1, caption
    invoke_virtual '->item(Landroid/widget/LinearLayout;ILjava/lang/String;)Landroid/widget/TextView;', p0, v2, v0, v1
end macro

; One Activity per screen. Back and Up both return to the list.
macro activity
    defmethod '->setupBoard(ILandroid/view/View;)V', ACC_PUBLIC or ACC_NATIVE

    method '-><init>()V', ACC_PUBLIC or ACC_CONSTRUCTOR, locals 0
        invoke_direct android.app.Activity.new, p0
        return_void
    end method

    method '->onCreate(Landroid/os/Bundle;)V', ACC_PUBLIC, locals 4
        invoke_super android.app.Activity.onCreate.Bundle, p0, p1
        invoke_virtual android.app.Activity.getIntent, p0
        move_result_object v0
        const_string v1, 'task'
        const_4 v2, 0
        invoke_virtual android.content.Intent.getIntExtra, v0, v1, v2
        move_result v0
        if_lez v0, .home
        const_4 v1, 7
        if_gt v0, v1, .home
        iput v0, p0, '->screen:I'
        invoke_virtual android.app.Activity.getActionBar, p0
        move_result_object v1
        if_eqz v1, .route
        const_4 v2, 1
        invoke_virtual android.app.ActionBar.setDisplayHomeAsUpEnabled, v1, v2
    .route:
        const_4 v1, 3
        if_lt v0, v1, .form
        const_string v1, LIBRARY
        invoke_static java.lang.System.loadLibrary, v1
        const_4 v1, 6
        if_lt v0, v1, .form
        new_instance v1, Board
        invoke_direct 'Ldev/forgeandroid/seven/Board;-><init>(Landroid/content/Context;)V', v1, p0
        invoke_virtual '->setupBoard(ILandroid/view/View;)V', p0, v0, v1
        return_void
    .form:
        invoke_virtual '->page()V', p0
        const_4 v1, 1
        if_ne v0, v1, .second
        invoke_virtual '->counterScreen()V', p0
        return_void
    .second:
        const_4 v1, 2
        if_ne v0, v1, .third
        invoke_virtual '->temperatureScreen()V', p0
        return_void
    .third:
        const_4 v1, 3
        if_ne v0, v1, .fourth
        invoke_virtual '->flightScreen()V', p0
        return_void
    .fourth:
        const_4 v1, 4
        if_ne v0, v1, .fifth
        invoke_virtual '->timerScreen()V', p0
        return_void
    .fifth:
        invoke_virtual '->contactsScreen()V', p0
        return_void
    .home:
        invoke_virtual '->page()V', p0
        iget_object v2, p0, '->root:Landroid/widget/LinearLayout;'
        sectionHeader 'ForgeDex'
        taskRow 1, 'Counter'
        taskRow 2, 'Temperature converter'
        sectionHeader 'ForgeDex + Zig'
        taskRow 3, 'Flight booker'
        taskRow 4, 'Timer'
        taskRow 5, 'Contacts (CRUD)'
        sectionHeader 'Zig'
        taskRow 6, 'Circle drawer'
        taskRow 7, 'Cells'
        return_void
    end method

    method '->onNavigateUp()Z', ACC_PUBLIC, locals 1
        invoke_virtual android.app.Activity.finish, p0
        const_4 v0, 1
        return v0
    end method
end macro
