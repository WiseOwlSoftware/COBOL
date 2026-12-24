      *>--- conformance-case
      *> id: dr3-program-word-of-two-programs
      *> rules: [SR-12.3.8.3-14, GR-12.3.8.4-10, DOC-A.1-163,
      *>    2014-SR-12.3.7.2-14, 2014-GR-12.3.7.3-10,
      *>    2002-SR-12.2.7.2-14, 2002-GR-12.2.7.3-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8551. PROGRAM D3VP writes no literal, two
      *> programs specified previously in the compilation group
      *> have the name D3VP (§2023:12.3.8.3 SR14; §2014:12.3.7.2
      *> SR14, §2002:12.2.7.2 SR14) and none is externalized D3VP.
      *> The text does not say which one the specifier names, and
      *> WiseOwl COBOL chooses none: determination D-R3
      *> (docs/conformance/3/D-R3.md) refuses it at the specifier
      *> with COBOL1508, which names both and the AS phrase that
      *> selects each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3VP AS "D3VPA".
       PROCEDURE DIVISION.
           DISPLAY "PA"
           GOBACK.
       END PROGRAM D3VP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3VP AS "D3VPB".
       PROCEDURE DIVISION.
           DISPLAY "PB"
           GOBACK.
       END PROGRAM D3VP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3VM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM D3VP.
       PROCEDURE DIVISION.
           CALL D3VP
           STOP RUN.
       END PROGRAM D3VM.
