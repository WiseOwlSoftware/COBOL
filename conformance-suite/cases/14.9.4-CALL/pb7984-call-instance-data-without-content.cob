      *>--- conformance-case
      *> id: pb7984-call-instance-data-without-content
      *> rules: [SR-14.9.4.3-20, 2002-SR-14.8.4.2-17,
      *>    2014-SR-14.9.4.2-20]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7984. The working-storage data of an instance object
      *> cannot cross BY REFERENCE (SR3, second sentence), so the
      *> argument without a phrase would be BY CONTENT by GR9a2, and
      *> "BY CONTENT shall not be omitted when identifier-4 is an
      *> identifier that is permitted as a receiving operand"
      *> (§2002:14.8.4.2 SR17, §2014:14.9.4.2 SR20, §2023:14.9.4.3
      *> SR20). Expected: COBOL9511. With the phrase written it is
      *> legal (pb7984_call_object_data_with_content).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984FP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM PB7984FP.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7984FC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           PROGRAM PB7984FP.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FW PIC X(4) VALUE "FACT".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           CALL PB7984FP USING BY CONTENT FW.
           DISPLAY "BACK " FW.
           GOBACK.
       END METHOD M1.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OW PIC X(4) VALUE "INST".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LS PIC X(4) VALUE "LOCL".
       PROCEDURE DIVISION.
           CALL PB7984FP USING OW.
           DISPLAY "BACK " OW.
           CALL PB7984FP USING LS.
           DISPLAY "BACK " LS.
           GOBACK.
       END METHOD M2.
       END OBJECT.
       END CLASS PB7984FC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7984FC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB7984FC.
       PROCEDURE DIVISION.
           INVOKE PB7984FC "M1".
           INVOKE PB7984FC "NEW" RETURNING O.
           INVOKE O "M2".
           STOP RUN.
       END PROGRAM PB7984F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984FP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "GOT " L.
           MOVE "GONE" TO L.
           GOBACK.
       END PROGRAM PB7984FP.
