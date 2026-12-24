      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-9
      *> rules: [2002-SR-14.8.22.2-9, 2002-SR-14.8.22.2-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.22.2 SR9: "Identifier-3 shall be an
      *> address-identifier or shall reference a data item defined in
      *> the file, working-storage, local-storage, linkage, or
      *> communication section." SR11: "Identifier-4 shall reference
      *> a data item defined in the file, working-storage,
      *> local-storage, linkage, or communication section." An item
      *> of the file, the working-storage, the local-storage and the
      *> linkage section is the argument, and then the returning
      *> item; the method moves its argument to its returning item,
      *> and YY to the argument. An address-identifier and the
      *> communication section are in g2inv42-cd-operand-reach.
       IDENTIFICATION DIVISION.
       CLASS-ID. INVSECC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. COPY-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(2).
       01 LR PIC X(2).
       PROCEDURE DIVISION USING LA RETURNING LR.
       P-1.
           MOVE LA TO LR
           MOVE "YY" TO LA.
       END METHOD COPY-IT.
       END FACTORY.
       END CLASS INVSECC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(2) VALUE "KK".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "INVSECS" USING A
           DISPLAY "LINKAGE ITEM IS " A
           STOP RUN.
       END PROGRAM INVSEC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVSECS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS INVSECC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "invsec.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(2).
       WORKING-STORAGE SECTION.
       01 W-A PIC X(2) VALUE "WW".
       LOCAL-STORAGE SECTION.
       01 L-A PIC X(2) VALUE "LL".
       LINKAGE SECTION.
       01 K-A PIC X(2).
       PROCEDURE DIVISION USING K-A.
       SUB-P.
           OPEN OUTPUT F
           MOVE "FF" TO F-R
           INVOKE INVSECC "COPY-IT" USING F-R RETURNING W-A
           DISPLAY "FILE TO WORKING-STORAGE " F-R " " W-A
           INVOKE INVSECC "COPY-IT" USING W-A RETURNING L-A
           DISPLAY "WORKING-STORAGE TO LOCAL-STORAGE " W-A " " L-A
           INVOKE INVSECC "COPY-IT" USING L-A RETURNING K-A
           DISPLAY "LOCAL-STORAGE TO LINKAGE " L-A " " K-A
           INVOKE INVSECC "COPY-IT" USING K-A RETURNING F-R
           DISPLAY "LINKAGE TO FILE " K-A " " F-R
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM INVSECS.
