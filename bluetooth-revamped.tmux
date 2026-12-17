#!/bin/sh

bluetooth_revamped_dir=$(cd "$(dirname "$0")" && pwd)
"${bluetooth_revamped_dir}/bin/bluetooth-revamped" apply
