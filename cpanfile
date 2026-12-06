requires 'Alien::Base', '2.00';
requires 'parent';

on configure => sub {
    requires 'Alien::Build', '0.32';
    requires 'Alien::Build::MM', '0.32';
};

on build => sub {
    requires 'Alien::Build', '0.32';
    requires 'Alien::Build::MM', '0.32';
    requires 'DBD::SQLite';
    requires 'File::ShareDir';
};

on test => sub {
    requires 'FFI::CheckLib';
    requires 'Test2::V0';
    requires 'Test::Alien';
};
