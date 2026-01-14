find_program(CTR_MAKEROM_EXE NAMES makerom)

function(ctr_create_cia target)
    cmake_parse_arguments(PARSE_ARGV 1 CTR_MAKEROM_CIA "" "TARGET;OUTPUT;RSF;MAJOR_VERSION;MINOR_VERSION;MICRO_VERSION" "")

    if (NOT CTR_MAKEROM_EXE)
        message(FATAL_ERROR "Could not find makerom: please set CTR_MAKEROM_EXE")
    endif()

    if(DEFINED CTR_MAKEROM_CIA_TARGET)
        set(intarget "${CTR_MAKEROM_CIA_TARGET}")
        set(outtarget "${target}")
    else()
        set(intarget "${target}")
        set(outtarget "${target}_cia")
    endif()

    if(NOT TARGET "${intarget}")
        message(FATAL_ERROR "ctr_create_cia: target '${intarget}' not defined")
    endif()

    if(DEFINED CTR_MAKEROM_CIA_OUTPUT)
        get_filename_component(CTR_MAKEROM_CIA_OUTPUT "${CTR_MAKEROM_CIA_OUTPUT}" ABSOLUTE BASE_DIR "${CMAKE_CURRENT_BINARY_DIR}")
    elseif(DEFINED CTR_MAKEROM_CIA_TARGET)
        set(CTR_MAKEROM_CIA_OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/${outtarget}.cia")
    else()
        __dkp_target_derive_name(CTR_MAKEROM_CIA_OUTPUT ${intarget} ".cia")
    endif()

    set(CTR_MAKEROM_ARGS "-f" "cia" "-elf" "$<TARGET_FILE:${intarget}>" "-o" "${CTR_MAKEROM_CIA_OUTPUT}")
    set(CTR_MAKEROM_DEPS ${intarget})

    if (DEFINED CTR_MAKEROM_CIA_RSF)
        cmake_path(ABSOLUTE_PATH CTR_MAKEROM_CIA_RSF BASE_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}")
        list(APPEND CTR_MAKEROM_ARGS "-rsf" "${CTR_MAKEROM_CIA_RSF}")
        list(APPEND CTR_MAKEROM_DEPS "${CTR_MAKEROM_CIA_RSF}")
    endif()

    if (DEFINED CTR_MAKEROM_CIA_MAJOR_VERSION)
        list(APPEND CTR_MAKEROM_ARGS "-major" "${CTR_MAKEROM_CIA_MAJOR_VERSION}")
    endif()
    if (DEFINED CTR_MAKEROM_CIA_MINOR_VERSION)
        list(APPEND CTR_MAKEROM_ARGS "-minor" "${CTR_MAKEROM_CIA_MINOR_VERSION}")
    endif()
    if (DEFINED CTR_MAKEROM_CIA_MICRO_VERSION)
        list(APPEND CTR_MAKEROM_ARGS "-micro" "${CTR_MAKEROM_CIA_MICRO_VERSION}")
    endif()

    add_custom_command(
            OUTPUT "${CTR_MAKEROM_CIA_OUTPUT}"
            COMMAND "${CTR_MAKEROM_EXE}" ${CTR_MAKEROM_ARGS}
            DEPENDS ${CTR_MAKEROM_DEPS}
            COMMENT "Building CIA executable target ${outtarget}"
            VERBATIM
    )

    add_custom_target(${outtarget} ALL DEPENDS "${CTR_MAKEROM_CIA_OUTPUT}")
    dkp_set_target_file(${outtarget} "${CTR_MAKEROM_CIA_OUTPUT}")
endfunction()
