      *>--- conformance-case
      *> id: invoke_sends_a_boolean_expression
      *> rules: [2002-SR-14.8.22.2-20, 2014-SR-14.9.22.2-21,
      *>    SR-14.9.23.3-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.22.2 SR20 (§2014:14.9.22.2 SR21, §2023:14.9.23.3
      *> SR21): "Identifier-5 and any identifier specified in
      *> arithmetic-expression-1 or boolean-expression-1 is a sending
      *> operand." P and Q are formal parameters of a function, and "A
      *> formal parameter of a function shall not be used as a
      *> receiving operand" (§2002:13.6.2 SR5), so P B-AND Q is legal
      *> here only because both send. B"1100" and B"1010" give
      *> B"1000". The method stores B"1111" in its parameter, and P
      *> and Q keep their values. Fails if an identifier of the
      *> expression is taken as a receiving operand, or if the
      *> expression is evaluated, or the argument passed, in the
      *> storage of P or Q.
       IDENTIFICATION DIVISION.
       CLASS-ID. G7IBC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE-BITS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-B PIC 1(4).
       PROCEDURE DIVISION USING L-B.
           IF L-B = B"1000"
               DISPLAY "THE METHOD HAS 1000"
           ELSE
               DISPLAY "THE METHOD HAS ANOTHER VALUE"
           END-IF
           MOVE B"1111" TO L-B.
       END METHOD TAKE-BITS.
       END FACTORY.
       END CLASS G7IBC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G7IBF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G7IBC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC 1(4).
       01  Q PIC 1(4).
       01  RES PIC X(8).
       PROCEDURE DIVISION USING P Q RETURNING RES.
       F-P.
           INVOKE G7IBC "TAKE-BITS" USING BY CONTENT P B-AND Q
           IF P = B"1100"
               DISPLAY "P KEEPS 1100"
           ELSE
               DISPLAY "P HAS CHANGED"
           END-IF
           IF Q = B"1010"
               DISPLAY "Q KEEPS 1010"
           ELSE
               DISPLAY "Q HAS CHANGED"
           END-IF
           MOVE "RETURNED" TO RES
           GOBACK.
       END FUNCTION G7IBF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7IBP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G7IBF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(8).
       01  B1 PIC 1(4) VALUE B"1100".
       01  B2 PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE G7IBF (B1 B2) TO W
           DISPLAY W
           STOP RUN.
       END PROGRAM G7IBP.
