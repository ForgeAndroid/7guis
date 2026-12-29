format binary as 'axml'
include 'dex/forgeaxml.inc'
include 'api/axml.inc'
include 'api/android/_root.inc'
include 'config.inc'
include 'icon.inc'

macro _manifest
    element 'manifest'
        attr_plain 'package', APP_PACKAGE
        android_attr android.attr.versionCode, 5
        android_attr android.attr.versionName, '0.4.1'
        element 'uses-sdk'
            attr_int android.attr.minSdkVersion.name, MIN_SDK
            attr_int android.attr.targetSdkVersion.name, 34
        end element
        element 'application'
            android_attr android.attr.theme, android.R.style.Theme_Material_Light.value
            attr_str android.attr.label.name, '7GUIs'
            android_attr android.attr.icon, R_ICON
            android_attr android.attr.extractNativeLibs, 1
            element 'activity'
                android_attr android.attr.name, 'dev.forgeandroid.seven.Main'
                android_attr android.attr.exported, 1
                android_attr android.attr.configChanges, $04A0
                element 'intent-filter'
                    element 'action'
                        android_attr android.attr.name, 'android.intent.action.MAIN'
                    end element
                    element 'category'
                        android_attr android.attr.name, 'android.intent.category.LAUNCHER'
                    end element
                end element
            end element
        end element
    end element
end macro
axml_file _manifest
