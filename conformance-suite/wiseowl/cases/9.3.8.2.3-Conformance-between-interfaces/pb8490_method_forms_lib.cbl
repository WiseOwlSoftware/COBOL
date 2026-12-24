      *> The first compilation group of pb8490_methods_of_another_group:
      *> the interface alone, with no class that implements it.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. P8490-Forms.
       PROCEDURE DIVISION.
       METHOD-ID. ZONED.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4).
       01 R PIC S9(4).
       PROCEDURE DIVISION USING A RETURNING R.
       END METHOD ZONED.
       METHOD-ID. BIN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP.
       01 R PIC S9(4) PACKED-DECIMAL.
       PROCEDURE DIVISION USING A RETURNING R.
       END METHOD BIN.
       METHOD-ID. FLT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A FLOAT-LONG.
       01 R FLOAT-SHORT.
       PROCEDURE DIVISION USING A RETURNING R.
       END METHOD FLT.
       END INTERFACE P8490-Forms.
