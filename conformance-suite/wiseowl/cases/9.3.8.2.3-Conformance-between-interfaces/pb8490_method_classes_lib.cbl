      *> The second compilation group of pb8490_methods_of_another_group:
      *> a class that implements the interface of the first. Each body
      *> holds its items another way than a plain MOVE does: ZONED
      *> stores by reference modification, BIN and FLT redefine.
       IDENTIFICATION DIVISION.
       CLASS-ID. P8490-Impl INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE P8490-Forms.
       OBJECT. IMPLEMENTS P8490-Forms.
       PROCEDURE DIVISION.
       METHOD-ID. ZONED.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4).
       01 R PIC S9(4).
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE A TO R
           MOVE "3" TO R (1:1)
           ADD 1 TO A.
       END METHOD ZONED.
       METHOD-ID. BIN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP.
       01 AX REDEFINES A PIC X(2).
       01 R PIC S9(4) PACKED-DECIMAL.
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE A TO R
           ADD 1 TO A.
       END METHOD BIN.
       METHOD-ID. FLT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A FLOAT-LONG.
       01 AX REDEFINES A PIC X(8).
       01 R FLOAT-SHORT.
       01 RX REDEFINES R PIC X(4).
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE A TO R
           ADD 1 TO A.
       END METHOD FLT.
       END OBJECT.
       END CLASS P8490-Impl.
