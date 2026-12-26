dd#!/bin/bash
#
# We are assuming we have a USB Router plugged in
# Will need expanding if we want to collect
# firmware through different means
#
# As such this script can be considered to be
# in Beta, proper versioning will be applied
# as versions progress
##########################################################################
#
#          Copyright 2026 (c) ISCI Security Solutions 
#
#   ISCI Security Solutions, hereafter "Licensor" provides this
#   software -Including but not limited to- relevant source code,
#   source code bundle(s), portable executable(s) and/or binary file(s)
#   in accordance with the terms and conditions as set forth in the
#       Apache License, Version 2.0 hereafter "the License"
#            
#   You, hereafter "Licensee" may not use this file except in compliance
#   with the License. Licensee may obtain a copy of the License at
#
#       http://www.apache.org/licenses/LICENSE-2.0
#
#   Unless required by applicable law or agreed to in writing, software
#   distributed under the License is distributed on an "AS IS" BASIS,
#   WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#   See the License for the specific language governing permissions and
#   limitations under the License.
#

# Coloring scheme for notifications and logo
ESC="\x1b["
RESET=$ESC"39;49;00m"
CYAN=$ESC"33;36m"
RED=$ESC"31;01m"
GREEN=$ESC"32;01m"

set -eou pipefail

# Warning
warning(){
    echo -e "\n$RED [!] $1 $RESET\n"
};

# Green notification
notification() {
    echo -e "\n$GREEN [+] $1 $RESET\n"
};

# Cyan notification
notification_b() {
    echo -e "\n$CYAN [-] $1 $RESET\n"
};


flavor(){
    echo -e $CYAN"
    +==================================+
    |    _____ _____ _____ _____ 
    |   |_   _/  ___/  __ \_   _|
    |     | | \ `--.| /  \/ | |  
    |     | |  `--. \ |     | |  
    |    _| |_/\__/ / \__/\_| |_ 
    |    \___/\____/ \____/\___/ 
    |     Security      Solutions
    L_______<<<<<<<<   __   <<<<<<<<<  $RESET"
    echo -e "
+--------              ---    ----------   -----+
| This shell script is intended to assist
| with firmware analysis by extracting said
| firmware with the `dd` utility.
|
| We're assuming there is a USB enabled device
| that can be connected to perform the extraction
| The process is mostly automated and we
| provide a logfile and SHAsum as well.
|

    "
}


fault(){
    warning "\nAn unexpected error ocurred\n"
    read -p "Press enter to exit..." null
    exit 1
}


validate_device() {
    if [[ ! -b "$targ" ]]; then
        warning "Invalid block device"
        exit 1
    fi
}


validate_out() {
    if [[ -z "$dir" || -d "$dir" || -e "$dir" ]]; then
        warning "Invalid output file or file already exists"
        exit 1
    fi
}

# Function to run `dd` opperations
ddops(){
    targ=$1    
    dir=$2
    
    notification "Starting firmware extraction"
    # We're splitting output to stdout and a log file
    sudo dd if="$targ" of="$dir" bs=64K status=progress conv=fsync | tee -a "$dir-SHASUM.log" || fault
    
    notification_b "Extraction completed..."
    sleep 1.5 && clear
    
    notification "Generating SHA256 checksum"
    echo -e "
    
+----------shasum----------+ 
" >> "$dir-SHASUM.log"
  
    sha256sum "$dir" | tee -a "$dir-SHASUM.log"
    notification "Done"
    
}


# Main function
main(){
    notification "Listing mount points"

    sudo lsblk -o NAME,PATH,SIZE,TYPE,FSTYPE,MOUNTPOINTS
    sudo lsusb

    notification "Select device"
    read -r -p "Target[/dev/fullpath]: " targ
    
    # Validate target device
    validate_device
    notification_b "Validated succesfully"
    sleep 1.5 && clear

    notification "Select outfile location:"
    read -r -p "Outfile[/dir/full/path]: " dir
   
    # Validate output location
    validate_out
    notification_b "Validated succesfully"
    sleep 1.5 && clear

    # Extract
    notification_b "Start extraction?"
    read -r -p "Y/n: " choice

    if [[ "$choice" == "N" || "$choice" == "n" ]]; then
        warning "Exiting Script"
        exit 0
    else
        # Start extraction
        ddops "$targ" "$dir"
    fi
}

# Check to see if we're root    
if [[ "$EUID" -ne 0 ]]; then
   warning "This script must run as root"
   exit 1
else
    main
fi
