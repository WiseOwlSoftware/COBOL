      *>--- conformance-case
      *> id: declaratives-header-missing
      *> rules: [FMT-14.2.1, 1985-SR-IV.6.4.1.1-p1, 2002-SR-14.2-p1,
      *>    2014-SR-14.3-p1, SR-14.3-p1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: declaratives-header-missing-ok
      *> source-format: fixed
      *>---
      *> §2023:14.3 (§1985:IV 6.4.1.1): declarative sections shall be
      *> preceded by the key word DECLARATIVES and followed by END
      *> DECLARATIVES. The header is missing before ERR-S. The control
      *> writes it, with the USE statement of the section. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECLNOH.
       PROCEDURE DIVISION.
       ERR-S SECTION.
       ERR-P.
           DISPLAY "D".
<<     END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "B"
           STOP RUN.
