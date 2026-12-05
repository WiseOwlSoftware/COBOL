      *>--- conformance-case
      *> id: pb5580-inherited-copy-unavailable
      *> rules: [GR-11.3.4-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5580 (decision 2026-12-03, docs/OO_DESIGN.md): a class
      *> of several superclasses derives from the first and carries
      *> every other superclass off the first one's lineage as a copy
      *> made from that superclass's source (2002 9.3.9 NOTE: "as if
      *> their source code had a copy of the superclass definitions").
      *> P58UC INHERITS FROM P58UA P58UB, and only P58UB inherits BASE,
      *> the standard class the runtime implements, so BASE would have
      *> to be copied: refused COBOL8989. Naming P58UB first, or giving
      *> P58UA BASE too, is the same program WiseOwl COBOL builds.
       IDENTIFICATION DIVISION.
       CLASS-ID. P58UA.
       END CLASS P58UA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58UB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS P58UB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58UC INHERITS FROM P58UA P58UB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58UA
           CLASS P58UB.
       END CLASS P58UC.
