*>--- conformance-case
*> id: qualifiers-not-in-order
*> rules: [SR-8.4.2.2.3-4, 2002-SR-8.4.1.1.2-4, 2014-SR-8.4.1.1.2-4]
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.4.2.2.3 SR4 (§2014:8.4.1.1.2 SR4, §2002:8.4.1.1.2 SR4): "Qualifiers shall be specified in the order of
*> successively more inclusive levels in the hierarchy." T is within G, so E OF T OF G is the order; E OF G OF T is
*> refused, COBOL1639, although E, T and G are unique.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QORDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 T.
             03 E PIC X VALUE "1".
       PROCEDURE DIVISION.
           DISPLAY E OF G OF T
           STOP RUN.
