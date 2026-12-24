*>--- conformance-case
*> id: group_usage_bit_over_a_bit_subgroup
*> rules: [SR-13.18.29.3-2, 2014-SR-13.18.29.2-2,
*>    2002-SR-13.16.27.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.29.3 SR2: "When the BIT phrase is specified, USAGE
*> BIT is implied for the subject of the entry. A USAGE clause
*> shall not be explicitly specified for the subject of the
*> entry, but USAGE BIT may be implicitly specified. All
*> elementary items subordinate to the subject of the entry shall
*> be explicitly or implicitly described as usage bit, class and
*> category boolean. All subordinate group items shall be
*> explicitly or implicitly described as GROUP-USAGE BIT."
*> The control of pb79-group-usage-subordinate-conflict: the same
*> program with the violation removed (the subordinate group is
*> GROUP-USAGE BIT).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C086.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BG GROUP-USAGE BIT.
          05 B1 PIC 1(2).
          05 SUB GROUP-USAGE BIT.
             10 N1 PIC 1(2).
       PROCEDURE DIVISION.
           STOP RUN.
