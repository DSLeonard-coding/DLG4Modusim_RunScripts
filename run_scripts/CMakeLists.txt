# D.S. Leonard 2026  run_scripts/CMAkeLists.txt
# Build project specific script files.

set (CWD ${CMAKE_CURRENT_SOURCE_DIR})
set (CBD ${CMAKE_CURRENT_BINARY_DIR})

set(DLG4_SIMDIR ${CWD})
configure_file(
        "${CWD}/templates/init.in"
        "${CBD}/${DLG4_APPNAME}_init"
        @ONLY
)

set(DLG4_INSTALL_DIR ${CMAKE_INSTALL_PREFIX})
configure_file(
        "${CWD}/templates/run_jobs.sh.in"
        "${CWD}/run_jobs.sh"
        @ONLY
)

install(FILES "${CBD}/generated_scripts/${DLG4_APPNAME}_init.sh"
        DESTINATION "${CMAKE_INSTALL_PREFIX}/.local/bin"
        PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE
        GROUP_READ GROUP_EXECUTE
        WORLD_READ WORLD_EXECUTE)