      *>--- conformance-case
      *> id: pb7920-initialize-replacing-address-view-self
      *> rules: [SR-14.9.20.3-4, SR-8.4.3.1.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.9.20.3 SR4 (§2014:14.9.19.2 SR3,
      *> §2002:14.8.19.2 SR3): for the pointer and object categories
      *> a "SET statement with identifier-2 as the sending operand"
      *> shall be valid. Identifier-2 is any identifier format
      *> (§2023:8.4.3.1.3 SR1), so an address-identifier, an
      *> object-view and SELF are written there, as a SET statement
      *> writes them.
      *> Line 1: P holds the address of X, so B, based on P, is X's
      *> content. Line 2: Q holds the address of program PB7920SA,
      *> which the CALL runs. Lines 3 and 4: the object reference is
      *> the sending object, through its view and as SELF.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7920KA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SELFINIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET O TO NULL
           INITIALIZE O REPLACING OBJECT-REFERENCE DATA BY SELF
           IF O = SELF DISPLAY "SELF" ELSE DISPLAY "OTHER" END-IF.
       END METHOD SELFINIT.
       END FACTORY.
       END CLASS PB7920KA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920IR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7920KA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "ABC".
       01  P USAGE POINTER.
       01  Q USAGE PROGRAM-POINTER.
       01  O USAGE OBJECT REFERENCE FACTORY OF PB7920KA.
       01  O2 USAGE OBJECT REFERENCE FACTORY OF PB7920KA.
       01  B PIC X(3) BASED.
       PROCEDURE DIVISION.
           INITIALIZE P REPLACING DATA-POINTER DATA BY ADDRESS OF X
           SET ADDRESS OF B TO P
           DISPLAY "P=" B
           INITIALIZE Q REPLACING PROGRAM-POINTER DATA
               BY ADDRESS OF PROGRAM "PB7920SA"
           CALL Q
           SET O TO PB7920KA
           INITIALIZE O2 REPLACING OBJECT-REFERENCE DATA
               BY O AS FACTORY OF PB7920KA
           IF O2 = O DISPLAY "VIEW" ELSE DISPLAY "OTHER" END-IF
           INVOKE O2 "SELFINIT"
           STOP RUN.
       END PROGRAM PB7920IR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920SA.
       PROCEDURE DIVISION.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM PB7920SA.
