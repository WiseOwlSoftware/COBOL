*>--- conformance-case
*> id: pb5922-call-content-pointer-move-rule-2014
*> rules: [GR-14.2.3-9]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB5922 - a diagnostic at --std 2014 cites the rule of 2014. A POINTER passed BY CONTENT to a PIC X(8)
      *> formal of a prototyped program is refused COBOL1688 under §2014:14.8.1.2.2: "Otherwise, the conformance rules are the same as for a MOVE statement"
      *>   cite.py: OK  §2014:14.8.1.2.2, item 2 d
      *> and a MOVE refuses a sender of class pointer under §2014:14.9.24.2 SR1: "The class of identifier-1 or identifier-2
      *> shall not be index, object, or pointer."  cite.py: OK  §2014:14.9.24.2 SR1
      *> The message names the MOVE rule of 2014, never the 2023 number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P14S IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
       END PROGRAM PB5922P14S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P14.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB5922P14S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
           CALL PB5922P14S USING BY CONTENT P
           STOP RUN.
       END PROGRAM PB5922P14.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922P14S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION USING L.
           GOBACK.
       END PROGRAM PB5922P14S.
