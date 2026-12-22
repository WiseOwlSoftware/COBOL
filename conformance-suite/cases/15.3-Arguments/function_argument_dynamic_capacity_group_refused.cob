      *>--- conformance-case
      *> id: function_argument_dynamic_capacity_group_refused
      *> rules: [AR-15.3-p3]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.3 p3 (AR-15.3-p3): "A
      *> variable-length group shall be referenced as an argument to a
      *> function only when explicitly permitted in the function
      *> definition."
      *> The one violation is a function argument that is a
      *> variable-length group because it holds a dynamic-capacity
      *> table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFTVLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG.
          05 E OCCURS DYNAMIC PIC X.
       01 F PIC XX.
       01 S PIC X(10).
       PROCEDURE DIVISION.
      *> line 11 is the legal control, line 12 is refused COBOL1627
           MOVE FUNCTION UPPER-CASE(F) TO S
           MOVE FUNCTION UPPER-CASE(VG) TO S
           STOP RUN.
