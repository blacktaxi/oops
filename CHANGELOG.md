# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
LuaRocks rockspec revisions (the `-N` in `0.2.1-1`) only change packaging, so they
don't get their own entries.

## [Unreleased]

## [0.2.1] - 2026-11-28

### Fixed

- `class(nil) { ... }` now creates an anonymous class, like `class { ... }`.
  Before, it failed with "attempt to concatenate a nil value".
- Editor support (lua-language-server): instances created by calling a class now
  have the class's type, so completion and field checks work on them
  ([#6](https://github.com/blacktaxi/oops/pull/6), thanks @errantepiphany).
- Editor support (lua-language-server): removed false warnings on the different
  `class(...)` call forms, such as `C()` "requires 1 argument" and
  `oops.class 'Name'` "cannot assign `string` to `OopsClass`"
  ([#7](https://github.com/blacktaxi/oops/pull/7)).

### Changed

- The rockspec's source URL now uses `git+https://` instead of `git://`.
- The LÖVE examples moved to `examples/love2d/` and gained a README.

## [0.2] - 2025-04-14

### Added

- Class fields and methods: define them in a `__class` table inside the class
  definition, then use them on the class itself (`Counter:increment()`).
  Subclasses inherit class methods but get their own copies of class fields.
- Metamethods (operator overloading): `__add`, `__eq`, `__lt`, `__tostring`,
  `__call`, `__concat` and the other standard metamethods can be defined in the
  class definition, and subclasses inherit them.
- LuaCATS type annotations, for editor support with lua-language-server.
- Examples: metamethods, and two LÖVE games (breakout and particles).

### Fixed

- Assigning to a field on a subclass instance now updates the parent instance,
  so the subclass's methods and inherited methods called via `self.__super` see
  the same value. Before, the value was stored only on the subclass instance,
  so `self.__super` methods didn't see it and could fail with a nil error.

### Changed

- The library source moved from `lib/oops.lua` to `src/oops.lua`. This only
  matters if you copy the file into your project instead of using LuaRocks.
- Tested on Lua 5.1, 5.2, 5.4 and LuaJIT 2.1.

## [0.1] - 2014-12-21

First release on LuaRocks.

- `class { ... }` defines a class; calling the class creates an instance and runs
  its `__init` method.
- Named and anonymous classes: `class 'Name' { ... }`, `class { ... }`.
- Single inheritance: `class(Parent) { ... }` and `class('Name', Parent) { ... }`,
  with the parent instance available as `self.__super`.
- `isclass`, `isobject` and `isinstanceof` helpers.
- The module itself is callable: `require 'oops' { ... }`.
- Readable `tostring()` output for classes and objects.
- Tested on Lua 5.1, 5.2 and LuaJIT.

[Unreleased]: https://github.com/blacktaxi/oops/compare/v0.2.1...HEAD
[0.2.1]: https://github.com/blacktaxi/oops/compare/v0.2...v0.2.1
[0.2]: https://github.com/blacktaxi/oops/compare/v0.1...v0.2
[0.1]: https://github.com/blacktaxi/oops/releases/tag/v0.1
