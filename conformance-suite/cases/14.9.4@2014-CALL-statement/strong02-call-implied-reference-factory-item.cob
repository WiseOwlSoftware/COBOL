      *>--- conformance-case
      *> id: strong02-call-implied-reference-factory-item
      *> rules: [2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3,
      *>    SR-14.9.4.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_4_2-3-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR3 (§2002:14.8.4.2 SR3, §2023:14.9.4.3 SR3):
      *> "If the BY REFERENCE phrase is specified or implied,
      *> identifier-2 shall not be defined in the working-storage or
      *> file section of a factory or an instance object." The argument
      *> has no BY phrase, so BY REFERENCE is implied, and it is an item
      *> of the working-storage section of a factory object.
      *> Fails if the marked line is accepted in silence.
       CLASS-ID. S02IRC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-W PIC X(4) VALUE "data".
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P1.
<<         CALL "S02IRS" USING OBJ-W
           GOBACK.
       END METHOD M1.
       END FACTORY.
       END CLASS S02IRC.
       PROGRAM-ID. S02IRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02IRC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S02IRC "M1"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM S02IRP.
       PROGRAM-ID. S02IRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       S1.
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM S02IRS.
