      *>--- conformance-case
      *> id: redefines_beside_based_typedef_constant_record
      *> rules: [SR-13.16.3-3, 2014-SR-13.16.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.16.2 SR3 bars REDEFINES from the data description
      *> entry that has a BASED, CONSTANT RECORD or TYPEDEF clause. The
      *> clauses are legal in entries of their own: W-B redefines W-A;
      *> V-BASED is based; T-PAIR is a type declaration whose
      *> subordinate entry T-HALVES redefines T-WHOLE; W-CONST is a
      *> constant record. REDEFINES in an entry subordinate to a
      *> TYPEDEF entry is not in the same entry.
      *> W-B divides WXYZ into W and XYZ, and T-HALVES divides LR into
      *> L and R. Fails if REDEFINES is refused beside, or below, an
      *> entry with one of the three clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFSEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "WXYZ".
       01  W-B REDEFINES W-A.
           05  W-B1 PIC X.
           05  W-B2 PIC X(3).
       01  V-BASED PIC X(5) BASED.
       01  T-PAIR TYPEDEF.
           05  T-WHOLE PIC X(2).
           05  T-HALVES REDEFINES T-WHOLE.
               10  T-LEFT  PIC X.
               10  T-RIGHT PIC X.
       01  V-PAIR TYPE T-PAIR.
       01  W-CONST CONSTANT RECORD.
           05  W-C1 PIC X(2) VALUE "C1".
           05  W-C2 PIC X(2) VALUE "C2".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-B1 " " W-B2
           ALLOCATE V-BASED
           MOVE "BASED" TO V-BASED
           DISPLAY V-BASED
           MOVE "LR" TO T-WHOLE OF V-PAIR
           DISPLAY T-LEFT OF V-PAIR " " T-RIGHT OF V-PAIR
           DISPLAY W-C1 " " W-C2
           STOP RUN.
