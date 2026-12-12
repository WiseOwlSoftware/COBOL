*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1383-call-convention-undefined-name
*> rules: [GR-7.3.9.3-2, GR-8.3.2.2-L4.2, GR-8.3.2.2-L5.2, GR-9.3.5.3-2, DOC-A.1-68]
*> portable: unverified
*>---
      *> kb/Work PB1383 -- ISO 7.3.9.2: >>CALL-CONVENTION { COBOL |
      *> call-convention-name-1 }; 7.3.9.3 GR2 b): "When
      *> call-convention-name-1 is specified, that program-name or
      *> method-name is treated as a literal" mapped in a manner defined
      *> by the implementor. WiseOwl COBOL defines no call-convention-name
      *> (docs/CONFORMANCE.md DOC-A.1-68), so XYZZY selects no convention
      *> and no mapping: the directive is malformed, COBOL1911. (Before
      *> the fix any COBOL word was accepted and the COBOL-word mapping
      *> silently applied.)
       >>CALL-CONVENTION XYZZY
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1383M.
       PROCEDURE DIVISION.
           CALL "n1383s"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1383S.
       PROCEDURE DIVISION.
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM N1383S.
       END PROGRAM N1383M.
*>--- test
*> id: pb1383_call_convention_cobol
*> rules: [GR-7.3.9.3-2, GR-8.3.2.2-L5.2, DOC-A.1-68]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1383 -- ISO 7.3.9.3 GR2 a): "When COBOL is specified,
      *> that program-name or method-name is treated as a COBOL word that
      *> maps to the externalized name" by the mapping used for a name with
      *> no AS phrase -- WiseOwl COBOL's is case-insensitive
      *> (docs/CONFORMANCE.md DOC-A.1-68). COBOL is the one convention
      *> WiseOwl COBOL defines, so >>CALL-CONVENTION COBOL is accepted and
      *> CALL "p1383s" reaches PROGRAM-ID P1383S: IN SUB, then BACK.
       >>CALL-CONVENTION COBOL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1383M.
       PROCEDURE DIVISION.
           CALL "p1383s"
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1383S.
       PROCEDURE DIVISION.
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM P1383S.
       END PROGRAM P1383M.
