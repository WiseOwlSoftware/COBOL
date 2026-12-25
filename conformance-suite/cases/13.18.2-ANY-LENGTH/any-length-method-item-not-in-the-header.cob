      *>--- conformance-case
      *> id: any-length-method-item-not-in-the-header
      *> rules: [2002-SR-13.16.2.2-2, 2014-SR-13.18.2.2-3,
      *>    SR-13.18.2.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: any-length-method-item-not-in-the-header-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.2.2 SR2 (§2014:13.18.2.2 SR3, §2023:13.18.2.3 SR3):
      *> the subject of the entry in a contained program or a method
      *> shall be referenced in its procedure division header as "a
      *> formal parameter with the BY REFERENCE phrase" or as the
      *> returning item.
      *> The item of the method is not in the header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALMNREF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ALMNREFK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ALMNREF.
       IDENTIFICATION DIVISION.
       CLASS-ID. ALMNREFK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01  K PIC X.
<<     01  L PIC X ANY LENGTH.
       PROCEDURE DIVISION USING K.
           DISPLAY K.
       END METHOD SHOW.
       END OBJECT.
       END CLASS ALMNREFK.
