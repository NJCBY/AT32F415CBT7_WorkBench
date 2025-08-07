{
    files = {
        [[project\src\main.c]]
    },
    values = {
        [[E:\gcc-arm-none-eabi-10.3\bin\arm-none-eabi-gcc]],
        {
            "-fvisibility=hidden",
            "-O3",
            [[-Icmsis\core_support]],
            [[-Icmsis\device_support]],
            [[-Idrivers\inc]],
            [[-Iproject\inc]],
            [[-Ibsp\inc]],
            [[-Iapp\inc]],
            "-DAT32F415CBT7",
            "-DUSE_STDPERIPH_DRIVER",
            "-Os",
            "-mcpu=cortex-m4",
            "-mthumb",
            "-Wall",
            "-fdata-sections",
            "-ffunction-sections",
            "-mfloat-abi=soft",
            "-DNDEBUG"
        }
    },
    depfiles_format = "gcc",
    depfiles = "main.o: project\\src\\main.c project\\inc/at32f415_wk_config.h  cmsis\\device_support/at32f415.h cmsis\\core_support/core_cm4.h  cmsis\\core_support/cmsis_version.h cmsis\\core_support/cmsis_compiler.h  cmsis\\core_support/cmsis_gcc.h cmsis\\core_support/mpu_armv7.h  cmsis\\device_support/system_at32f415.h drivers\\inc/at32f415_def.h  project\\inc/at32f415_conf.h drivers\\inc/at32f415_crm.h  drivers\\inc/at32f415_debug.h drivers\\inc/at32f415_flash.h  drivers\\inc/at32f415_gpio.h drivers\\inc/at32f415_misc.h  drivers\\inc/at32f415_pwc.h project\\inc/wk_debug.h  project\\inc/at32f415_wk_config.h project\\inc/wk_gpio.h  project\\inc/wk_system.h app\\inc/app_main.h\
"
}