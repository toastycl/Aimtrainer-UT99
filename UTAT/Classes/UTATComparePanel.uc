class UTATComparePanel extends UWindowDialogClientWindow;
var UTATPanel Setup;
var UWindowEditControl A,B,DPI;
var UWindowSmallButton Start,Back;
var string Status;
function UWindowEditControl Field(int Y,string Caption,string Value)
{
    local UWindowEditControl E;
    E=UWindowEditControl(CreateControl(class'UWindowEditControl',16,Y,360,22));
    E.SetText(Caption);E.SetValue(Value);return E;
}
function Created()
{
    Super.Created();
    A=Field(64,"Sensitivity A",string(GetPlayerOwner().MouseSensitivity));
    B=Field(98,"Sensitivity B",string(GetPlayerOwner().MouseSensitivity*1.1));
    DPI=Field(132,"Mouse DPI (optional)","");
    Start=UWindowSmallButton(CreateControl(class'UWindowSmallButton',16,212,180,24));Start.SetText("Start comparison");
    Back=UWindowSmallButton(CreateControl(class'UWindowSmallButton',206,212,170,24));Back.SetText("Back");
}
function bool ValidNumber(string S,bool Decimal)
{
    local int I,Dots,Digits;
    local string Ch;
    for(I=0;I<Len(S);I++)
    {
        Ch=Mid(S,I,1);
        if(Ch=="." && Decimal) Dots++;
        else if(InStr("0123456789",Ch)<0) return False;
        else Digits++;
    }
    return Digits>0 && Dots<=1 && Len(S)<=10;
}
function Notify(UWindowDialogControl C,byte E)
{
    local float VA,VB;
    Super.Notify(C,E);if(E!=DE_Click) return;
    if(C==Back) {ParentWindow.Close();return;}
    if(C!=Start || Setup==None) return;
    VA=float(A.GetValue());VB=float(B.GetValue());
    if(!ValidNumber(A.GetValue(),True) || !ValidNumber(B.GetValue(),True) || VA==VB || VA<0.01 || VB<0.01 || VA>100 || VB>100)
    { Status="Enter two different sensitivities from 0.01 to 100.";return; }
    if(DPI.GetValue()!="" && (!ValidNumber(DPI.GetValue(),False) || Len(DPI.GetValue())>5 || int(DPI.GetValue())<1 || int(DPI.GetValue())>64000))
    { Status="DPI: leave empty or enter 1 to 64000.";return; }
    Setup.StartA=VA;Setup.StartB=VB;Setup.StartDPI=int(DPI.GetValue());ParentWindow.Close();Setup.Notify(Setup.StartButton,DE_Click);
}
function Paint(Canvas C,float X,float Y)
{
    Super.Paint(C,X,Y);C.Font=Root.Fonts[F_Normal];C.DrawColor.R=24;C.DrawColor.G=24;C.DrawColor.B=24;
    ClipText(C,16,12,"COMPARE / A-B, then B-A on a second route");
    ClipText(C,16,34,"Keep the same DPI and fire style for all four rounds.");
    ClipText(C,16,174,Status);
}
