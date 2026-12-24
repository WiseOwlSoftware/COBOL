      *>--- conformance-case
      *> id: suite14_invoke_method_of_interface
      *> rules: [SR-14.9.23.3-4, 2014-SR-14.9.22.2-4,
      *>    2002-SR-14.8.22.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:14.9.22.2 SR4: "The value of literal-1 shall be the name
      *> of a method, subject to the following conditions", nine of
      *> them, by the description of identifier-1.
      *> The legal side of each. S14IMTB and its subclass S14IMTC have
      *> a factory method WHO and an object method WHO; ASKF is only in
      *> the factory interface of S14IMTC and ASKO only in its instance
      *> interface; TAG is in the interface S14IMTI, which S14IMTB
      *> implements.
      *> a: FACTORY OF S14IMTC. b: S14IMTC. c: FACTORY OF ACTIVE-CLASS.
      *> d: ACTIVE-CLASS. e: S14IMTI. f: SELF in a factory method. g:
      *> SELF in an object method. h: SUPER in a factory method. i:
      *> SUPER in an object method. The text shown names the class and
      *> the interface the method came from.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14IMTM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14IMTC
           INTERFACE S14IMTI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FC USAGE OBJECT REFERENCE FACTORY OF S14IMTC.
       01  OC USAGE OBJECT REFERENCE S14IMTC.
       01  IR USAGE OBJECT REFERENCE S14IMTI.
       01  W PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           SET FC TO S14IMTC
           INVOKE FC "WHO" RETURNING W
           DISPLAY "A " W
           INVOKE FC "ASKF"
           INVOKE S14IMTC "NEW" RETURNING OC
           INVOKE OC "WHO" RETURNING W
           DISPLAY "B " W
           INVOKE OC "ASKO"
           SET IR TO OC
           INVOKE IR "TAG" RETURNING W
           DISPLAY "E " W
           STOP RUN.
       END PROGRAM S14IMTM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14IMTI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(9).
       PROCEDURE DIVISION RETURNING R.
       END METHOD TAG.
       END INTERFACE S14IMTI.

       IDENTIFICATION DIVISION.
       CLASS-ID. S14IMTB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE S14IMTI.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(9).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE "B FACTORY" TO R.
       END METHOD WHO.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS S14IMTI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(9).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE "B OBJECT" TO R.
       END METHOD WHO.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAG.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(9).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE "INTERFACE" TO R.
       END METHOD TAG.
       END OBJECT.
       END CLASS S14IMTB.

       IDENTIFICATION DIVISION.
       CLASS-ID. S14IMTC INHERITS FROM S14IMTB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14IMTB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHO OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(9).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE "C FACTORY" TO R.
       END METHOD WHO.
       IDENTIFICATION DIVISION.
       METHOD-ID. ASKF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  AF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01  W PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           SET AF TO SELF
           INVOKE AF "WHO" RETURNING W
           DISPLAY "C " W
           INVOKE SELF "WHO" RETURNING W
           DISPLAY "F " W
           INVOKE SUPER "WHO" RETURNING W
           DISPLAY "H " W.
       END METHOD ASKF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHO OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(9).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE "C OBJECT" TO R.
       END METHOD WHO.
       IDENTIFICATION DIVISION.
       METHOD-ID. ASKO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  AO USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01  W PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           SET AO TO SELF
           INVOKE AO "WHO" RETURNING W
           DISPLAY "D " W
           INVOKE SELF "WHO" RETURNING W
           DISPLAY "G " W
           INVOKE SUPER "WHO" RETURNING W
           DISPLAY "I " W.
       END METHOD ASKO.
       END OBJECT.
       END CLASS S14IMTC.
