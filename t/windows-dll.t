#!/usr/bin/env perl
# FFI::CheckLib fixes its file-name rules for an OS when it loads, so it gets
# Windows' before anything else can load it
BEGIN { $FFI::CheckLib::os = 'MSWin32' }
use Test2::V0;
use Alien::Build;
use Config;
use Cwd qw( getcwd );
use FFI::CheckLib qw( find_lib );
use File::Spec;
use File::Temp qw( tempdir );

# Runs the alienfile's build sub as a Strawberry Perl would, whose dlext is
# 'xs.dll', and asks FFI::CheckLib under its Windows rules what it finds in
# dynamic/ -- the lookup Alien::Base->dynamic_libs makes on a share install.

my $share = eval {
  require DBD::SQLite;
  require File::ShareDir;
  File::ShareDir::dist_dir('DBD-SQLite');
};
skip_all 'DBD::SQLite share dir not available'
  unless $share && -f "$share/sqlite3ext.h";

my $work  = tempdir( CLEANUP => 1 );
my $stage = tempdir( CLEANUP => 1 );
open my $c, '>', "$work/sqlite-vec.c" or die $!;
print $c "#include <sqlite3ext.h>\nint vec_stub;\n";
close $c;

my $build = Alien::Build->load( File::Spec->rel2abs('alienfile') );
$build->install_prop->{stage} = $stage;
my $hook = $build->meta->{hook}{build}[0];

my ( $ok, $err );
{
  # the Config values of the Strawberry Perl 5.42 in the CPAN Testers reports
  my $config = tied %Config;
  local $config->{dlext} = 'xs.dll';
  local $config->{so}    = 'dll';
  local $^O = 'MSWin32';

  my $cwd = getcwd();
  chdir $work or die $!;
  $ok  = eval { $hook->($build); 1 };
  $err = $@;
  chdir $cwd or die $!;
}
ok $ok, 'build sub succeeds' or diag $err;

my @libs = find_lib( lib => '*', libpath => "$stage/dynamic", systempath => [] );
is scalar @libs, 1, 'dynamic_libs finds the extension in dynamic/';

# load_extension without an entry point derives it from the file name:
# (lib)vec.* gives sqlite3_vec_init, the one sqlite-vec exports
like $libs[0], qr{[\\/](?:lib)?vec\.[^\\/]+\z}, 'file name gives SQLite the vec entry point';

done_testing;
