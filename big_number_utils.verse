
big_number<public> := struct<concrete>:
    Value : float = 0.0
    Exponent : int = 0

# - Formats a big_number into a string
BigNumber_FormatDisplay<public>(ValueIN : big_number):string=
    if (ValueIN.Value = 0):
        return "0"

    CorrectedNumber := BigNumber_NormalizeToNearestNumberSet(ValueIN)

    if:
        CorrectedNumber.Exponent < 3
        ValueAsInt := Floor[CorrectedNumber.Value]
    then:
        return "{ValueAsInt}"
    
    var ValueAsString : string = "{CorrectedNumber.Value}"

    var TargetLength : int = 4
    if(CorrectedNumber.Value >= 100.0):
        set TargetLength = 3

    if:
        RemovedValueAsString : string = ValueAsString.Remove[TargetLength, ValueAsString.Length]
        set ValueAsString = RemovedValueAsString
    
    if:
        SuffixIndex : int = Quotient[CorrectedNumber.Exponent, 3]
        set ValueAsString += NumberSuffixes[SuffixIndex]      

    ValueAsString

NumberSuffixes : []string = array{"-","K","M","B","T","Qa","Qi","Sx","Sp","Oc","No","De"}

# - Takes a big_number, and converts it to ensure a single-digit whole-number component for the Value field
# - Ex. 14.2 * 10^2  will become 1.42 * 10^3
BigNumber_Normalize<public>(Number : big_number):big_number=
    var NewExponent : int = Number.Exponent
    var NewValue : float = Number.Value

    if (NewValue <= 0.0):
        return NewResult := big_number{}

    loop:
        if (NewValue < 10.0):
            break
        set NewValue *= 0.1
        set NewExponent += 1
    
    loop:
        if (NewValue >= 1.0):
            break
        set NewValue *= 10.0
        set NewExponent -= 1      

    Result := big_number:
        Value := NewValue
        Exponent := NewExponent

# - Takes a big_number, and converts it to ensure a 1,2 or 3 digit whole-number component for the Value field.
# - Ex. 1.42K or 14.2K or 142K are all valid
BigNumber_NormalizeToNearestNumberSet(Number : big_number):big_number=
    var NewExponent : int = Number.Exponent
    var NewValue : float = Number.Value

    loop:
        if (Mod[NewExponent, 3] = 0):
            break

        set NewValue *= 10.0
        set NewExponent -= 1

    Result := big_number:
        Value := NewValue
        Exponent := NewExponent



# - Takes a float and returns a normalized big_number
NormalizeFloat<public>(RawAmount : float):big_number=
    InitialNumber := big_number{Value := RawAmount, Exponent := 0}
    BigNumber_Normalize(InitialNumber)

ToMsg<localizes>(String : string) : message = "{String}"
    
# - Converts a Float into a Normalized Message
# - Example: 1250.0 becomes "1.25K")
FToNormalMessage<public>(Cost : float, ?Prefix : ?string = false):message=
    NormalizedCost := NormalizeFloat(Cost)
    FormattedCost := BigNumber_FormatDisplay(NormalizedCost)
    if(PrefixString := Prefix?){ return ToMsg("{PrefixString}{FormattedCost}") }
    ToMsg("{FormattedCost}")