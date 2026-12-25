      *>--- conformance-case
      *> id: exit-raising-interface-not-conforming
      *> rules: [2002-SR-14.8.13.2-5, 2014-SR-14.9.13.2-5,
      *>    SR-14.9.14.3-5, GR-9.3.8.2.3-p2, 2014-SR-14.9.17.2-4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the conformance
      *>    rules between interfaces are among those the warning
      *>    mechanism checks (§2023:4.2.2)"}
      *> control: exit-raising-interface-not-conforming-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR5 (§2014:14.9.13.2 SR5, §2002:14.8.13.2 SR5):
      *> where identifier-1 names an interface, it "shall conform to an
      *> interface specified in the RAISING phrase". F is of EXIFB,
      *> which lacks the method of EXIFA, the only interface the phrase
      *> names. The control's F is of EXIFA. Fails if the marked line is
      *> accepted in silence. The statement is written over several
      *> lines so that the marked line holds the operand alone: the
      *> archaic EXIT PROGRAM of 2023 stands on another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXRINC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE EXIFA
           INTERFACE EXIFB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       01 F USAGE OBJECT REFERENCE EXIFB.
       PROCEDURE DIVISION RAISING EXIFA.
       MAIN-P.
           IF W = "Y"
               EXIT PROGRAM
                   RAISING
<<                 F
           END-IF.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM EXRINC.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. EXIFA.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE EXIFA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. EXIFB.
       END INTERFACE EXIFB.
