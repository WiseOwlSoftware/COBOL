      *>--- conformance-case
      *> id: pb5580-inherited-copy-unavailable
      *> rules: [GR-11.3.4-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5580 (decision 2026-12-03 and its 2026-12-05 addendum,
      *> docs/OO_DESIGN.md): a class of several superclasses derives
      *> from one of them and carries every other class of its lineage
      *> as a copy made from that class's source (2002 9.3.9 NOTE). The
      *> class it derives from is the first superclass whose lineage
      *> holds every class the compilation has no source for (the
      *> standard class BASE, an imported class) in the order the
      *> subclass's lineage inspects them. P58UC INHERITS FROM P58UA
      *> P58UB: P58UC's lineage is P58UC P58UA P58UZ P58UB BASE; P58UA's
      *> lacks BASE, and P58UB's (P58UB P58UZ BASE) puts P58UZ after
      *> P58UB where P58UC's puts it before, so neither serves and BASE
      *> would have to be copied: refused COBOL8989.
       IDENTIFICATION DIVISION.
       CLASS-ID. P58UZ.
       END CLASS P58UZ.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58UA INHERITS FROM P58UZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58UZ.
       END CLASS P58UA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58UB INHERITS FROM P58UZ BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58UZ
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
