# pisg-site-notes.tcl - say the changes of YOUR WEBSITE in #pisg, tagged [example.org] (set `label` below).
#
# This is not the PISG project (that is pisg-github.tcl, tagged [PISG]). It only belongs to the
# website deployment: anything written to /srv/pisg/announce.txt is said in the channel and removed.
# Lines come from scripts/site-announce.sh, which the git post-commit hook of your website repository calls, or
# which can be run by hand:   scripts/site-announce.sh "Privacy policy updated"
#
# Load from eggdrop.conf, after pisg-github.tcl:  source scripts/pisg-site-notes.tcl

namespace eval sitenotes {
    variable svc
    array set svc {
        chan  "#pisg"
        label "example.org"
        queue "/srv/pisg/announce.txt"
        secs  60
        max   5
    }

    proc tick {} {
        variable svc
        if {[validchan $svc(chan)] && [botonchan $svc(chan)] && [file exists $svc(queue)]} {
            # rename first: a line appended meanwhile goes to a fresh file, never lost
            set work "$svc(queue).work"
            if {![catch {file rename -force -- $svc(queue) $work} err]} {
                set lines {}
                if {![catch {open $work r} fh]} {
                    fconfigure $fh -encoding utf-8
                    foreach l [split [read $fh] "[$svc(label)]"] {
                        set l [string trim $l]
                        if {$l ne ""} { lappend lines $l }
                    }
                    close $fh
                }
                file delete -- $work
                set n 0
                foreach l $lines {
                    if {[incr n] > $svc(max)} { break }
                    puthelp "PRIVMSG $svc(chan) :[string range $l 0 400]"
                }
                if {$n > $svc(max)} {
                    puthelp "PRIVMSG $svc(chan) :\[$svc(label)\] ...and [expr {[llength $lines] - $svc(max)}] more changes: https://stats.example.org/pisg/"
                }
            } else {
                putlog "sitenotes: $err"
            }
        }
        schedule
    }

    # One timer only, even after a rehash that loads this file again.
    proc schedule {} {
        variable svc
        foreach t [utimers] {
            if {[lindex $t 1] eq "sitenotes::tick"} { killutimer [lindex $t 2] }
        }
        utimer $svc(secs) sitenotes::tick
    }

    schedule
    putlog "sitenotes: loaded, $svc(queue) -> $svc(chan) every $svc(secs) s"
}
