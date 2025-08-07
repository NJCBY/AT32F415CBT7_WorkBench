-- MCU配置参数
local mcu_config = {
    series = "AT32F415",
    model = "AT32F415CBT7",
    cpu = "cortex-m4",
    flash_size =128*1024,-- FLASH大小，128K
    ram_size = 32*1024,-- RAM大小，32K
    linker_script = "AT32F415xB_FLASH.ld"
}

-- 项目配置参数

source_dirs = {
        "app/src/*.c",
        "bsp/src/*.c",
        "drivers/src/*.c",
        "project/src/*.c",
        "cmsis/device_support/*.c"
    }
asm_files = {
        "cmsis/device_support/startup/gcc/startup_at32f415.s"
    }
include_dirs = {
        "cmsis/core_support",
        "cmsis/device_support",
        "drivers/inc",
        "project/inc",
        "bsp/inc",
        "app/inc"
    }
defines = {
        mcu_config.model,
        "USE_STDPERIPH_DRIVER"
    }
-- 编译选项配置
common_compile_flags = {
        "-mcpu=" .. mcu_config.cpu,
        "-mthumb",
        "-Wall -fdata-sections -ffunction-sections",
        "-mfloat-abi=soft",
        {force = true}
    }
debug_compile_flags = {
        "-Og",
        "-g -gdwarf-2"
    }
release_compile_flags = {
        "-Os"
    }


local colors = {
    red = "\27[31m",
    green = "\27[32m",
    yellow = "\27[33m",
    blue = "\27[34m",
    magenta = "\27[35m",
    cyan = "\27[36m",
    white = "\27[37m",
    reset = "\27[0m"
}

toolchain("gcc-arm-none-eabi-10.3")
    set_kind("standalone")
    set_sdkdir("E:/gcc-arm-none-eabi-10.3")
    set_bindir("E:/gcc-arm-none-eabi-10.3/bin")
toolchain_end()


target("at32f415cbt7")
    set_kind("binary")
    set_toolchains("gcc-arm-none-eabi-10.3")
    add_rules("mode.debug","mode.release")
    
    -- 添加源文件
    add_files(source_dirs)
    -- 添加汇编文件
    add_files(asm_files)
    -- 添加包含目录
    add_includedirs(include_dirs)
    -- 添加预定义
    add_defines(defines)

    -- 根据不同模式设置不同的编译选项
    if is_mode("debug") then    
     -- 合并通用和调试专用的编译选项
    add_cflags(table.unpack(common_compile_flags))
    add_cflags(table.unpack(debug_compile_flags))
    else
    -- 合并通用和发布专用的编译选项
    add_cflags(table.unpack(release_compile_flags))
    add_cflags(table.unpack(common_compile_flags))
    end
    add_ldflags(
            "-mcpu=" .. mcu_config.cpu,            
            "-L./",                        
            "-T cmsis/device_support/startup/gcc/linker/" .. mcu_config.linker_script,   
            "-Wl,--gc-sections", 
            "-Wl,--print-memory-usage",
            "--specs=nosys.specs",
            "--specs=nano.specs",
            "-lc -lm -lnosys",   
            "-Wl,--print-memory-usage",  -- 打印内存使用情况        
            {force = true}
        )
    add_asflags(
         "-Og",
        "-mcpu=" .. mcu_config.cpu,
        "-mthumb",
        "-x assembler-with-cpp",
        "-Wall -fdata-sections -ffunction-sections",
        "-g -gdwarf-2",{force = true}
    )

    set_targetdir("build")
    set_filename("output.elf")

    --自定义编译后脚本
    after_build(function (target) 
        print(colors.cyan..[[

    ╔══════════════════════════════════════════════════╗
    ║              POST-BUILD PROCESSING               ║
    ╚══════════════════════════════════════════════════╝
        ]]..colors.reset)

        local toolchain_bindir = "E:/gcc-arm-none-eabi-10.3/bin"
        local objcopy = path.join(toolchain_bindir, "arm-none-eabi-objcopy")
        local build_dir = "build"
        local elf_file = path.join(build_dir, "output.elf")
        local hex_file = path.join(build_dir, "output.hex")
        local bin_file = path.join(build_dir, "output.bin")

        if not os.isfile(elf_file) then
            print(colors.red.."  ❌ Error: ELF file not found: " .. elf_file..colors.reset)
            return
        end

        -- 生成 HEX 文件
        print("  🔄 Generating HEX file...")
        local result_hex = os.execv(objcopy, {"-O", "ihex", elf_file, hex_file})
        if result_hex ~= 0 then
            print(colors.yellow.."  ⚠️  Warning: Failed to generate HEX file"..colors.reset)
        else
            local hex_size = os.filesize(hex_file)
            print(colors.green.."  ✅ HEX file generated successfully ("..string.format("%.2f KB", hex_size/1024)..")"..colors.reset)
        end

        -- 生成 BIN 文件
        print("  🔄 Generating BIN file...")
        local result_bin = os.execv(objcopy, {"-O", "binary", elf_file, bin_file})
        if result_bin ~= 0 then
            print(colors.yellow.."  ⚠️  Warning: Failed to generate BIN file"..colors.reset)
        else
            local bin_size = os.filesize(bin_file)
            print(colors.green.."  ✅ BIN file generated successfully ("..string.format("%.2f KB", bin_size/1024)..")"..colors.reset)
        end
        
        -- 显示内存使用情况
        print(colors.cyan.."\n    ────────────────────────────────────────────────")
        print("    MEMORY USAGE REPORT")
        print("    ────────────────────────────────────────────────"..colors.reset)
        
        local size_cmd = path.join(toolchain_bindir, "arm-none-eabi-size")
        local size_result = os.iorunv(size_cmd, {"-B", elf_file})
        
        -- 解析size输出并计算内存使用率
        local text_size, data_size, bss_size = 0, 0, 0
        for line in string.gmatch(size_result, "[^\r\n]+") do
            if not string.find(line, "text") then  -- 跳过标题行
                local _, _, text, data, bss = string.find(line, "(%d+)%s+(%d+)%s+(%d+)")
                if text and data and bss then
                    text_size = tonumber(text)
                    data_size = tonumber(data)
                    bss_size = tonumber(bss)
                    break
                end
            end
        end
        
        -- 计算并显示内存使用率
        local flash_used = text_size + data_size
        local ram_used = data_size + bss_size
        
        local flash_percent = (flash_used / mcu_config.flash_size) * 100
        local ram_percent = (ram_used / mcu_config.ram_size) * 100
        
        -- 美化输出格式
        print("    "..string.format("%-12s %12s %12s %12s", "MEMORY", "USED", "TOTAL", "USAGE"))
        print("    "..string.rep("─", 50))
        
        -- 根据使用率选择颜色
        local flash_color = flash_percent > 80 and colors.red or flash_percent > 60 and colors.yellow or colors.green
        local ram_color = ram_percent > 80 and colors.red or ram_percent > 60 and colors.yellow or colors.green
        
        print("    "..flash_color..string.format("%-12s %10d B %10d B %10.2f%%", "Flash:", flash_used, mcu_config.flash_size, flash_percent)..colors.reset)
        print("    "..ram_color..string.format("%-12s %10d B %10d B %10.2f%%", "RAM:", ram_used, mcu_config.ram_size, ram_percent)..colors.reset)
        
        -- 添加可视化使用率条
        local function draw_usage_bar(percentage, width)
            local filled = math.floor(percentage / 100 * width)
            local bar = string.rep("█", filled) .. string.rep("░", width - filled)
            return bar
        end
        
        print("    ")
        print("    "..string.format("%-12s [%s] %.2f%%", "Flash usage:", draw_usage_bar(flash_percent, 20), flash_percent))
        print("    "..string.format("%-12s [%s] %.2f%%", "RAM usage:  ", draw_usage_bar(ram_percent, 20), ram_percent))
        
        -- 添加状态指示器
        local function get_status_text(percentage)
            if percentage > 80 then return "CRITICAL" 
            elseif percentage > 60 then return "WARNING" 
            else return "HEALTHY" end
        end
        
        local flash_status = get_status_text(flash_percent)
        local ram_status = get_status_text(ram_percent)
        
        local flash_status_color = flash_percent > 80 and colors.red or flash_percent > 60 and colors.yellow or colors.green
        local ram_status_color = ram_percent > 80 and colors.red or ram_percent > 60 and colors.yellow or colors.green
        
        print("    ")
        print("    Status: ")
        print("      "..flash_status_color.."• Flash: "..flash_status.." "..colors.reset..
              (flash_percent > 80 and "(Consider optimizing)" or 
               flash_percent > 60 and "(Moderate usage)" or 
               "(Plenty of space available)"))
        print("      "..ram_status_color.."• RAM:   "..ram_status.." "..colors.reset..
              (ram_percent > 80 and "(Consider optimizing)" or 
               ram_percent > 60 and "(Moderate usage)" or 
               "(Plenty of space available)"))

        print(colors.green..[[

    ╔══════════════════════════════════════════════════╗
    ║        ✅ POST-BUILD COMPLETED SUCCESSFULLY       ║
    ╚══════════════════════════════════════════════════╝
        ]]..colors.reset)
    end)
target_end()




task("flash")
    set_menu({usage = "xmake flash", description = "Download and reset via J-Link"})
    on_run(function ()
        local jlink = [[E:\JLink_V854\JLink.exe]]
        local script_path = "build/jlink_script.jlink"
        local hex_file = "build/output.hex"
        if not os.isfile(hex_file) then
            print("Error: HEX file not found: " .. hex_file)
            return
        end
        -- 创建J-Link脚本文件
        local script_content = string.format([[
            Device %s
            SelectInterface SWD
            Speed 12000
            Connect
            Halt CPU
            loadfile build/output.hex
            RX 1000
            Go
            Exit
            ]], mcu_config.model)
        
        -- 写入脚本文件
        local file = io.open(script_path, "w")
        if file then
            file:write(script_content)
            file:close()
            
            -- 执行J-Link命令
            os.exec(jlink .. " -CommandFile  " .. script_path)
            print("Download completed!")
            
            -- 可选：删除临时脚本文件
            os.rm(script_path)
        else
            print("Error: Failed to create J-Link script file")
        end
    end)
task_end()