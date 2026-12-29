format binary as 'dex'
include 'dex/forgedex.inc'
include 'api/android/_root.inc'
include 'api/android/app.inc'
include 'api/android/content.inc'
include 'api/android/content/res.inc'
include 'api/android/util.inc'
include 'api/android/view.inc'
include 'api/android/widget.inc'
include 'api/android/text.inc'
include 'api/android/graphics/drawable.inc'
include 'api/java/lang.inc'
include 'api/java/util.inc'
include 'api/java/text.inc'
include 'config.inc'

Main := 'Ldev/forgeandroid/seven/Main;'
Board := 'Ldev/forgeandroid/seven/Board;'

include 'shared/activity.inc'
include 'shared/widgets.inc'
include 'shared/listeners.inc'
include 'examples/01-counter/counter.inc'
include 'examples/02-temperature/temperature.inc'
include 'examples/03-flight/flight.inc'
include 'examples/04-timer/timer.inc'
include 'examples/05-crud/crud.inc'

macro _references
    deftype java.lang.Object
    deffield android.util.DisplayMetrics.density
    deffield android.util.TypedValue.resourceId
    deffield java.util.Locale.US
    defproto _listeners, "V", <"Landroid/app/DatePickerDialog$OnDateSetListener;", "Landroid/text/TextWatcher;", "Landroid/view/View$OnClickListener;", "Landroid/widget/SeekBar$OnSeekBarChangeListener;", "Ljava/lang/Runnable;">
end macro

macro _activity
    defclass Main, ACC_PUBLIC, android.app.Activity, _ifaces
    deffield '->screen:I', ACC_PRIVATE
    deffield '->root:Landroid/widget/LinearLayout;', ACC_PRIVATE
    activity
    widgets
    listeners
    counter
    temperature
    flight
    timer
    crud
end macro

macro _board
    defclass Board, ACC_PUBLIC, android.view.View
    defmethod '->onDraw(Landroid/graphics/Canvas;)V', ACC_PUBLIC or ACC_NATIVE
    defmethod '->onTouchEvent(Landroid/view/MotionEvent;)Z', ACC_PUBLIC or ACC_NATIVE
    method '-><init>(Landroid/content/Context;)V', ACC_PUBLIC or ACC_CONSTRUCTOR, locals 0
        invoke_direct android.view.View.new.Context, p0, p1
        return_void
    end method
end macro

dex_lists _board, _activity, _references
macro _interfaces
    _ifaces = _listeners_tl
end macro
dex_file _interfaces
