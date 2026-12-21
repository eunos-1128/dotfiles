set-env PATH $E:HOME"/.local/bin:"$E:PATH

use builtin

# prompt theme
use github.com/zzamboni/elvish-themes/chain
chain:init

if (has-external screenfetch) { screenfetch }

# ls aliases
fn ls {|@a| e:ls --color=auto $@a }
fn ll {|@a| ls -l $@a }
fn la {|@a| ls -a $@a }
fn l {|@a| ls -CF $@a }
