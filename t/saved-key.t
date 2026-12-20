# See LICENSE in the project root.
use strict;
use warnings;
use File::Temp qw(tempdir);
use FindBin;
use Test::More;

require "$FindBin::Bin/../wifi-menu.pl";
my $dir = tempdir( CLEANUP => 1 );
my $path = "$dir/profile";
for my $case (
    [ '', 0 ], [ " wpakey ''", -1 ], [ ' wpakey 1234567', -1 ],
    [ ' wpakey 12345678', 8 ], [ ' wpakey ' . 'x' x 63, 63 ],
    [ ' wpakey ' . 'x' x 64, -1 ], [ ' wpakey 0x' . 'a' x 64, 66 ],
    [ ' wpakey 0x' . 'g' x 64, -1 ], [ ' wpakey "test key"', 8 ],
) {
    my ( $field, $expected ) = @$case;
    open my $out, '>', $path or die $!;
    print {$out} "join dummy$field\n";
    close $out or die $!;
    # Convert the CLI failure into an exception without touching a device.
    no warnings qw(redefine once);
    local *main::die_tool = sub { die "invalid profile\n" };
    my $length = eval { my ( undef, $key ) = parse_saved_config($path);
        length $key };
    is( $@ eq "invalid profile\n" ? -1 : $length, $expected,
        "profile with field length " . length($field) );
}
done_testing();
