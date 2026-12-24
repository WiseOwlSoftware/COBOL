      *>--- conformance-case
      *> id: order_table_literal_boolean
      *> rules: [2002-SR-12.2.6.2-10]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR10: "Literal-4 and literal-9 shall be
      *> alphanumeric or national literals". Literal-9 is a boolean
      *> literal here, so the entry is illegal whatever literals
      *> the implementor allows (§2002:12.2.6.3 GR17). The numeric
      *> literal is in g2spn03-order-table-literal-numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDBOOL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT1 IS B"1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
