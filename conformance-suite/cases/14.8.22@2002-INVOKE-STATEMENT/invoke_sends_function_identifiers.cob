      *>--- conformance-case
      *> id: invoke_sends_function_identifiers
      *> rules: [2002-SR-14.8.22.2-20, 2014-SR-14.9.22.2-21,
      *>    SR-14.9.23.3-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.22.2 SR20 (§2014:14.9.22.2 SR21, §2023:14.9.23.3
      *> SR21): "Identifier-5 and any identifier specified in
      *> arithmetic-expression-1 or boolean-expression-1 is a sending
      *> operand." "A function-identifier shall not be specified as a
      *> receiving operand" (§2002:8.4.2.2.2 SR1), so it can stand
      *> here for no other reason than that it sends. Fails if an
      *> argument is taken as a receiving operand: the statement is
      *> then refused.
       IDENTIFICATION DIVISION.
       CLASS-ID. X5SFC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-TEXT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC X(4).
       PROCEDURE DIVISION USING L-X.
           DISPLAY "TEXT " L-X.
       END METHOD SHOW-TEXT.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-NUMBER.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  N-E PIC ZZZ9.
       LINKAGE SECTION.
       01  L-N PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-N.
           MOVE L-N TO N-E
           DISPLAY "NUMBER " N-E.
       END METHOD SHOW-NUMBER.
       END FACTORY.
       END CLASS X5SFC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5SFP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS X5SFC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "abcd".
       01  N PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE X5SFC "SHOW-TEXT"
               USING BY CONTENT FUNCTION UPPER-CASE (W)
           INVOKE X5SFC "SHOW-NUMBER"
               USING BY VALUE FUNCTION MAX (N 3)
           INVOKE X5SFC "SHOW-NUMBER"
               USING BY VALUE FUNCTION MAX (N 3) + 1
           DISPLAY W
           STOP RUN.
       END PROGRAM X5SFP.
