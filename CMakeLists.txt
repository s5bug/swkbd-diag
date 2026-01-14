cmake_minimum_required(VERSION 3.30)
project(swkbd_diag
        LANGUAGES C
        VERSION 0.1.0
)
include("ctr_create_cia.cmake")

set(CMAKE_C_STANDARD 23)
set(CMAKE_VERBOSE_MAKEFILE on)

add_executable(${PROJECT_NAME} src/main.c)
configure_file(swkbd_diag.rsf swkbd_diag.rsf COPYONLY)

ctr_generate_smdh(${PROJECT_NAME}.smdh
        NAME "SwKbd Diagnostic"
        DESCRIPTION "v${PROJECT_VERSION}"
        AUTHOR "Aly"

)
ctr_create_3dsx(${PROJECT_NAME}
        SMDH ${PROJECT_NAME}.smdh
)

ctr_create_cia(${PROJECT_NAME}
        RSF ${PROJECT_NAME}.rsf
        MAJOR_VERSION ${PROJECT_VERSION_MAJOR}
        MINOR_VERSION ${PROJECT_VERSION_MINOR}
        MICRO_VERSION ${PROJECT_VERSION_PATCH}
)
