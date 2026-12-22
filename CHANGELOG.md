Version 2.0.0
-------------
_21 Dec 2026_

**Breaking changes:**
- `OutputRegistry` is no longer an actor. Its methods are synchronous, so remove `await` from calls to them.
- `OutputLog.stop()` is synchronous.

**Improvements:**
- `OutputLog` is thread-safe.


Version 1.0.1
-------------
_04 Mar 2026_

**Project changes:**
- Add platform requirements for Swift concurrency support


Version 1.0.0
-------------
_28 Feb 2026_

Initial release
