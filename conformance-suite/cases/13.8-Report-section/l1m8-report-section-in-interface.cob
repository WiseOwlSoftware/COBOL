*>--- conformance-case
*> id: l1m8-report-section-in-interface
*> rules: [SR-13.8.3-1, 2014-SR-13.8.2-1, 2002-SR-13.7.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: interface_method_without_a_report_section
*> requires: [A.4.11]
*> source-format: free
*>---
      *> ISO §2023:13.8.3 SR1 — a REPORT SECTION within an INTERFACE definition
      *> Rule: "The report section shall not be specified within an
      *>   interface definition."
      *>   cite.py: OK  §2023:13.8.3 SR1  (Syntax rule)
      *> The interface-definition general format (§2023:10.6.1) has NO
      *> data-division slot - only the options paragraph, the
      *> environment division and the procedure division - so the one
      *> place a data division, and so a REPORT SECTION, can stand
      *> inside an interface definition is a method prototype ("A
      *> method-definition in an interface-definition defines a method
      *> prototype", cite.py: OK §2023:10.6.1, the NOTE). That is the
      *> shape here: prototype SPEAK carries an (empty) REPORT SECTION
      *> and is otherwise a bare header.
      *> Expected: COBOL1519, the method-definition placement rule: a
      *>   method prototype is a method definition ("Method definitions
      *>   within an interface definition define method prototypes",
      *>   cite.py: OK §2023:9.3.7), and §2023:13.8.3 SR1 admits the report
      *>   section within a class definition "only in a factory definition
      *>   or an instance definition, but not in a method definition". The
      *>   prototype-body screen's §2023:10.6.2 SR4e restates it and draws
      *>   no second error (kb/Work PB6239). The refusal pins that message.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M8NI.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1M8NI.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1M8NIF.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       REPORT SECTION. *> <<
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE L1M8NIF.
