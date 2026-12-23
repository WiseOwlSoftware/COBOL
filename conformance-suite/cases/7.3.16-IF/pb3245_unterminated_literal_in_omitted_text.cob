*>--- conformance-case
*> id: pb3245_unterminated_literal_in_omitted_text
*> rules: [GR-7.3.16.4-3, SR-7.2.1-p2, 2014-SR-7.2-p2]
*> source-format: free
*> portable: unverified
*>---
*> ISO 7.3.16.4 3): "If constant-conditional-expression-1 evaluates to
*> FALSE, all lines of text-2 are included in the resultant text and all
*> lines of text-1 are omitted from the resultant text". The omitted text-1
*> holds a literal its line never closes. Omitting text-1 from the resultant
*> text does not lift 7.2.1: "The following elements and the separators
*> required to distinguish them shall be syntactically correct in the
*> initial source text and library text: ... alphanumeric, boolean, and
*> national literals", and text-1 is initial source text. So the open
*> literal is refused (COBOL5563) at every edition with compiler directives
*> (kb/Work PB7674).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3245OMIT.
PROCEDURE DIVISION.
>>DEFINE PB3245-FLAG AS 0
>>IF PB3245-FLAG = 1
    DISPLAY "NEVER CLOSED
>>ELSE
    DISPLAY "OK".
>>END-IF
    STOP RUN.
