      *>--- conformance-case
      *> id: pb6868-compute-boolean-operator-size-error-85
      *> rules: [1985-FMT-VI.6.8.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6868 item 4. A refusal at 85. §1985:VI.6.8.2
      *> prints one COMPUTE format, "COMPUTE identifier-1 ROUNDED =
      *> arithmetic-expression-1" with the SIZE ERROR phrases
      *> (cite.py --check OK); 1985 has no boolean operator and no
      *> boolean COMPUTE. The program writes B-AND, B-OR, B-XOR and
      *> B-NOT beside the SIZE ERROR phrases and ROUNDED, so WiseOwl
      *> refuses it at 85 with COBOL0900 at the operators, and
      *> with no rule of the later editions' boolean COMPUTE
      *> format; a compiler that accepts it fails. From 2002 the
      *> same statement is a boolean COMPUTE that prints no SIZE
      *> ERROR phrase: pb3830-compute-boolean-size-error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6868BS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A    PIC 9(4).
       01  X    PIC 9(4) VALUE 1100.
       01  F    PIC X VALUE "-".
       PROCEDURE DIVISION.
       P1.
           COMPUTE A ROUNDED = X B-AND "1010"
               ON SIZE ERROR MOVE "E" TO F
               NOT ON SIZE ERROR MOVE "N" TO F
           END-COMPUTE.
           COMPUTE A = X B-OR "0011" ON SIZE ERROR MOVE "E" TO F.
           COMPUTE A = B-NOT X B-XOR "1111"
               NOT ON SIZE ERROR MOVE "N" TO F.
           STOP RUN.
