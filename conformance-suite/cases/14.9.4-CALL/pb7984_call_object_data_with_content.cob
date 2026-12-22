      *>--- conformance-case
      *> id: pb7984_call_object_data_with_content
      *> rules: [SR-14.9.4.3-20, 2002-SR-14.8.4.2-17,
      *>    2014-SR-14.9.4.2-20, 2014-SR-14.9.4.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7984. The working-storage data of a factory or an
      *> instance object cannot cross BY REFERENCE (SR3, second
      *> sentence) and may receive, so the program-prototype CALL
      *> passes it with BY CONTENT written, and the callee's store
      *> reaches a copy. "BY CONTENT shall not be omitted when
      *> identifier-4 is an identifier that is permitted as a receiving
      *> operand" (§2002:14.8.4.2 SR17, §2014:14.9.4.2 SR20,
      *> §2023:14.9.4.3 SR20). An item of the method's local-storage
      *> meets SR3: without a phrase it is BY REFERENCE, and the store
      *> reaches it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984DP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM PB7984DP.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7984DC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           PROGRAM PB7984DP.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FW PIC X(4) VALUE "FACT".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           CALL PB7984DP USING BY CONTENT FW.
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
           CALL PB7984DP USING BY CONTENT OW.
           DISPLAY "BACK " OW.
           CALL PB7984DP USING LS.
           DISPLAY "BACK " LS.
           GOBACK.
       END METHOD M2.
       END OBJECT.
       END CLASS PB7984DC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7984DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB7984DC.
       PROCEDURE DIVISION.
           INVOKE PB7984DC "M1".
           INVOKE PB7984DC "NEW" RETURNING O.
           INVOKE O "M2".
           STOP RUN.
       END PROGRAM PB7984D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7984DP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "GOT " L.
           MOVE "GONE" TO L.
           GOBACK.
       END PROGRAM PB7984DP.
