#!/usr/bin/expect
# SPDX-FileCopyrightText: 2021, Carles Fernandez-Prades <carles.fernandez@cttc.es>
# SPDX-License-Identifier: MIT
set timeout -1
set install_dir [lindex $argv 1]
set installer [lindex $argv 0]

if {$argc != 2} {
    puts stderr "Usage: accept-eula.sh <installer> <install_dir>"
    exit 2
}

spawn $installer $install_dir
set timeout 2
expect {
    "ERROR: Invalid options:" {
        set timeout -1
        expect eof
        wait
        spawn $installer -d $install_dir
    }
    timeout { }
    eof {
        set result [wait]
        exit [lindex $result 3]
    }
}

set timeout 600
expect {
    "*Press Enter to display the license agreements*" {
        puts stderr "accept-eula: opening license viewer"
        send -- "\r"
        exp_continue
    }
    "*press RETURN*" {
        puts stderr "accept-eula: continuing past license viewer prompt"
        send -- "\r"
        after 500
        puts stderr "accept-eula: closing license viewer"
        send -- "q"
        exp_continue
    }
    -re {Enter target directory for SDK \(default:[^\r\n]*\):} {
        puts stderr "accept-eula: selecting SDK target $install_dir"
        send -- "$install_dir\r"
        exp_continue
    }
    -re {(?i)(accept|agree)[^\r\n]*>} {
        send -- "y\r"
        exp_continue
    }
    eof { }
    timeout {
        puts stderr "Timed out waiting for the installer"
        exit 1
    }
}

set result [wait]
set exit_status [lindex $result 3]
if {$exit_status != 0} {
    exit $exit_status
}
