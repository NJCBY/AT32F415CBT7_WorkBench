{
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
            "-Og",
            "-mcpu=cortex-m4",
            "-mthumb",
            "-x",
            "assembler-with-cpp",
            "-Wall",
            "-fdata-sections",
            "-ffunction-sections",
            "-g",
            "-gdwarf-2"
        }
    },
    depfiles = "build\\.objs\\at32f415cbt7\\cross\\arm\\release\\cmsis\\device_support\\startup\\gcc\\startup_at32f415.s.o:  cmsis\\device_support\\startup\\gcc\\startup_at32f415.s\
",
    files = {
        [[cmsis\device_support\startup\gcc\startup_at32f415.s]]
    },
    depfiles_format = "gcc"
}