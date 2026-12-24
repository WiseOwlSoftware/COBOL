      *>--- conformance-case
      *> id: g2_class_truth_values_by_representation
      *> rules: [2002-GR-8.8.4.1.3.3-3]
      *> accept: [2002]
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE.
      *> §2002:8.8.4.1.3 with bytes no portable program can write: the
      *> implementor specifies the representation of a binary and of a
      *> packed-decimal item and the characters a hexadecimal literal
      *> stands for (WiseOwl: 9999 is the largest value of PIC 9(4), so
      *> X"FFFF" is out of range; X"ABCD" holds no decimal digits; X"80"
      *> is no character of STANDARD-1). g2_class_truth_values holds
      *> the portable forms.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CLT02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET G2STD IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X4 PIC X(4).
       01  GB.
           05  GBN PIC 9(4) USAGE BINARY.
       01  GP.
           05  GPK PIC 9(3) USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE X"FFFF" TO GB
           IF GBN IS NUMERIC DISPLAY "A14=T" ELSE DISPLAY "A14=F"
           END-IF
           MOVE X"ABCD" TO GP
           IF GPK IS NUMERIC DISPLAY "A15=T" ELSE DISPLAY "A15=F"
           END-IF
           MOVE X"41804243" TO X4
           IF X4 IS G2STD DISPLAY "F2=T" ELSE DISPLAY "F2=F" END-IF
           IF X4 IS NOT G2STD DISPLAY "N2=T" ELSE DISPLAY "N2=F"
           END-IF
           STOP RUN.
