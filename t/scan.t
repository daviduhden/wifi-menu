# See LICENSE in the project root.
use strict;
use warnings;
use FindBin;
use Test::More;

require "$FindBin::Bin/../wifi-menu.pl";
my @networks = parse_scan_output(<<'SCAN');
    ieee80211: nwid current chan 9
    nwid bare chan 1
    nwid "Cafe Wifi" chan 3
    nwid "Second SSID" chan 6
    nwid "Cafe Wifi" chan 8
    nwid "Foo"Bar baz" chan 10
    nwid "A chan B" chan 11
    nwid "quoted" chan 12
    nwid 0x0102 chan 13
    nwid "" chan 14
SCAN

is_deeply(
    \@networks,
    [
        { display => 'bare',          ssid => 'bare' },
        { display => '"Cafe Wifi"',   ssid => 'Cafe Wifi' },
        { display => '"Second SSID"', ssid => 'Second SSID' },
        { display => '"Foo"Bar baz"', ssid => 'Foo"Bar baz' },
        { display => '"A chan B"',    ssid => 'A chan B' },
        { display => '"quoted"',      ssid => '"quoted"' },
        { display => '0x0102',        ssid => '0x0102' },
    ],
    'retain the printed form and deduplicate by the actual SSID'
);
done_testing();
