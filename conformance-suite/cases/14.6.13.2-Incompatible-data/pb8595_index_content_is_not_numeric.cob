*>--- conformance-case
*> id: pb8595_index_content_is_not_numeric
*> rules: [GR-14.6.13.2-2, GR-14.9.39.4-2, GR-13.18.60.4-10, 2014-GR-14.6.12.2-2,
*>    2014-GR-14.9.35.3-2, 2002-GR-14.5.12.2-1, 2002-GR-14.8.35.3-2]
*> accept: {from: 2002}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> The content of an index data item, read with EC-DATA checked, wherever the
*> item is stored.
*>
*> "Incompatible data exists when the content of a sending operand is not valid
*> only in the following cases" (2002 14.5.12.2, 2014 14.6.12.2, 2023
*> 14.6.13.2), and the cases name a boolean, a numeric and a numeric-edited
*> sending operand. An index data item is none: "The class and category of an
*> index data item are index" (2023 13.18.60.4 GR10). So no statement that
*> reads one sets EC-DATA-INCOMPATIBLE, and SET gives the occurrence number
*> that was stored (2023 14.9.39.4 GR2).
*>
*> "The actual values are compared without conversion" when index data items
*> and index-names are compared (2023 8.8.4.2.13).
*>   L1: an EXTERNAL item: 04, equal, greater.
*>   L2: a BASED item: 05.
*>   L3: an item whose record is redefined: 06.
*>   L4: an item passed BY REFERENCE, read and changed by the called program:
*>       07 there, 08 on return.
*>   L5: an element of a redefined table of index data items: 09.
*>   L6: SEARCH VARYING an EXTERNAL item: it steps with the index-name, from 1
*>       to the third element: 03.
*>   L7: the control, a numeric item of a redefined record whose content is not
*>       numeric: CAUGHT.
>>TURN EC-DATA CHECKING ON
identification division.
program-id. pb8595a.
data division.
working-storage section.
01 xe usage index external.
01 gb based.
   03 xb usage index.
01 gr.
   03 xr usage index.
01 rr redefines gr pic x.
01 xa usage index.
01 gt.
   03 xt usage index occurs 3.
01 rt redefines gt pic x.
01 y usage index.
01 t.
   03 e pic 9 occurs 9 indexed by ix.
01 n pic 99.
01 gn.
   03 bad pic 99.
01 rn redefines gn pic xx.
procedure division.
declaratives.
h section.
    use after exception condition ec-data-incompatible.
h-p.
    display "CAUGHT".
    resume at next statement.
end declaratives.
main section.
main-p.
    set ix to 4.
    set xe to ix.
    set y to xe.
    perform show-y.
    if xe = ix display "L1 equal" else display "L1 not equal" end-if.
    set ix to 3.
    if xe > ix display "L1 greater" else display "L1 not greater" end-if.

    allocate gb.
    set ix to 5.
    set xb to ix.
    set y to xb.
    perform show-y.

    set ix to 6.
    set xr to ix.
    set y to xr.
    perform show-y.

    set ix to 7.
    set xa to ix.
    call "pb8595b" using xa.
    set y to xa.
    perform show-y.

    set ix to 9.
    set xt (2) to ix.
    set y to xt (2).
    perform show-y.

    move "123456789" to t.
    set ix to 1.
    set xe to ix.
    search e varying xe
        when e (ix) = 3 set y to xe
    end-search.
    perform show-y.

    move "A1" to rn.
    move bad to n.
    stop run.
show-y.
    set ix to y.
    set n to ix.
    display n.

identification division.
program-id. pb8595b.
data division.
working-storage section.
01 u.
   03 f pic 9 occurs 9 indexed by iy.
01 m pic 99.
linkage section.
01 lx usage index.
procedure division using lx.
p1.
    set iy to lx.
    set m to iy.
    display m.
    set iy up by 1.
    set lx to iy.
    goback.
end program pb8595b.
end program pb8595a.
