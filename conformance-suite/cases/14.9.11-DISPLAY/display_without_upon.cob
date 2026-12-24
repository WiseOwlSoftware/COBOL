*>--- conformance-case
*> id: display_without_upon
*> rules: [GR-14.9.11.4-8, 2014-GR-14.9.10.3-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2014:14.9.10.3 GR8: "If the UPON phrase is not specified, the implementor's standard display device is used." The control
*> of display_upon_undeclared_name, which adds the UPON phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. UPONX.
PROCEDURE DIVISION.
M1.
    DISPLAY "A"
    STOP RUN.
