      *>--- conformance-case
      *> id: RV-15_19_1-T1_4
      *> rules: [RV-15.19.1-T1.4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.19.1. The class of the CONVERT result for NATIONAL and
      *> HEX. An output test: the program must translate and run at 2023
      *> and DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONVNHEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X VALUE "A".
       01 L PIC ZZ9.
       PROCEDURE DIVISION.
      *> §2023:15.19.1 table: NATIONAL and HEX gives type national,
      *> so the four digits "4100" occupy eight bytes.
           MOVE FUNCTION BYTE-LENGTH(FUNCTION CONVERT(S ANUM NAT HEX))
               TO L
           DISPLAY "BYTES=" L
           DISPLAY "[" FUNCTION DISPLAY-OF(
               FUNCTION CONVERT(S ANUM NAT HEX)) "]"
           STOP RUN.
