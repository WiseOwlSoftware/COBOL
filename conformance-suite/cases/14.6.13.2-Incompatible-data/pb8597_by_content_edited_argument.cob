*>--- conformance-case
*> id: pb8597_by_content_edited_argument
*> rules: [GR-14.6.13.2-4, GR-14.6.13.2-p1, GR-14.2.3-9, GR-14.9.25.4-5,
*>    2014-GR-14.6.12.2-4, 2014-GR-14.6.12.2-p1, 2002-GR-14.5.12.2-2,
*>    2002-GR-14.5.12.2-p1]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> A numeric-edited argument passed BY CONTENT with EC-DATA checked, when the
*> called program is named by a data item, so the calling program does not know
*> the formal parameters.
*>
*> The program has a program-specifier in the REPOSITORY paragraph, so the
*> argument is the sending operand of "a MOVE statement" whose receiving operand
*> is a record described as the formal parameter (2023 14.2.3 GR9). "De-editing
*> takes place only when the sending operand is a numeric-edited data item and
*> the receiving item is a numeric or a numeric-edited data item" (2023
*> 14.9.25.4 GR5), and incompatible data in a numeric-edited item is a case of "a
*> de-editing MOVE statement" alone (2023 14.6.13.2 GR4, 2014 14.6.12.2 GR4,
*> 2002 14.5.12.2 GR2).
*>   L1: valid content, to a numeric-edited formal (de-edited, edited again) and
*>       to an alphanumeric one (its characters).
*>   L2: content that is no editing result, to the alphanumeric formal: its
*>       characters, and nothing is raised.
*>   L3: the same content to the numeric-edited formal: CAUGHT, and the program
*>       is not called.
*>   L4: a floating-point numeric-edited argument is de-edited too: 15.00.
>>TURN EC-DATA CHECKING ON
identification division.
program-id. pb8597s is prototype.
data division.
linkage section.
01 a pic zz9.99.
01 b pic x(9).
procedure division using by reference a b.
end program pb8597s.

identification division.
program-id. pb8597m.
environment division.
configuration section.
repository.
    program pb8597s.
data division.
working-storage section.
01 e pic zzz9.9.
01 f pic +9.9e+99.
01 g.
   03 h pic zz9.99.
01 r redefines g pic x(6).
01 nm pic x(8) value "pb8597s".
procedure division.
declaratives.
d section.
    use after exception condition ec-data-incompatible.
d-p.
    display "CAUGHT".
    resume at next statement.
end declaratives.
main section.
main-p.
    move 12.5 to e.
    display "L1".
    call nm using by content e by content e.
    move "ABC" to r.
    display "L2".
    call nm using by content e by content h.
    display "L3".
    call nm using by content h by content e.
    move 15 to f.
    display "L4".
    call nm using by content f by content e.
    stop run.
end program pb8597m.

identification division.
program-id. pb8597s.
data division.
linkage section.
01 a pic zz9.99.
01 b pic x(9).
procedure division using by reference a b.
p1.
    display "[" a "][" b "]".
    goback.
end program pb8597s.
