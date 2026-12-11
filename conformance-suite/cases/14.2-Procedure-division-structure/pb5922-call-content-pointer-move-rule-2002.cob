*>--- conformance-case
*> id: pb5922-call-content-pointer-move-rule-2002
*> rules: [GR-14.2.3-9]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB5922 - a diagnostic at --std 2002 cites the rule of 2002. A POINTER passed BY CONTENT to a PIC X(8)
      *> formal of a prototyped program is refused COBOL1688 under §2002:14.7.1.2.2: "Otherwise, the conformance rules are the same as for a MOVE statement"
      *>   cite.py: OK  §2002:14.7.1.2.2, item 2 d
      *> and a MOVE refuses a sender of class pointer under §2002:14.8.24.2 SR1: "The class of identifier-1 or identifier-2
      *> shall not be index, object, or pointer."  cite.py: OK  §2002:14.8.24.2 SR1
      *> The message names the MOVE rule of 2002, never the 2023 number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P02S IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
       END PROGRAM PB5922P02S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB5922P02S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           CALL PB5922P02S USING BY CONTENT P
           STOP RUN.
       END PROGRAM PB5922P02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P02S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB5922P02S.
