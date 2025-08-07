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
    depfiles = "led.o: bsp\\src\\led.c\
",
    files = {
        [[bsp\src\led.c]]
    },
    depfiles_format = "gcc"
}