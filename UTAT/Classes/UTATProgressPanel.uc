class UTATProgressPanel extends UWindowDialogClientWindow;
var UTATStore Store;
var UWindowComboControl Groups;
var UWindowSmallButton Back;
function Created()
{
    local int I,J;
    local string K;
    Super.Created();Store=new(None) class'UTATStore';
    Groups=UWindowComboControl(CreateControl(class'UWindowComboControl',12,42,480,20));
    Groups.SetEditable(False);Groups.SetButtons(True);Groups.SetSize(480,20);Groups.EditBoxWidth=470;
    for(I=0;I<Clamp(Store.CompletedCount,0,64);I++) {
        K=Store.GroupName(I);
        for(J=0;J<I;J++) if(Store.GroupName(J)==K) break;
        if(I==J) Groups.AddItem(K,string(I));
    }
    if(Store.CompletedCount>0) Groups.SetSelectedIndex(0);
    Back=UWindowSmallButton(CreateControl(class'UWindowSmallButton',12,272,150,22));Back.SetText("Back");
}
function Paint(Canvas C,float X,float Y)
{
    local int I,J,N,Idx;
    Super.Paint(C,X,Y);C.Font=Root.Fonts[F_Normal];C.DrawColor.R=24;C.DrawColor.G=24;C.DrawColor.B=24;
    ClipText(C,12,12,"MY PROGRESS / last 64 completed timed rounds");
    if(Store.CompletedCount<=0) {ClipText(C,12,86,"Finish a timed round to start tracking progress.");return;}
    Idx=int(Groups.GetValue2());
    for(I=0;I<3;I++) ClipText(C,12,76+20*I,Store.ProgressLine(Idx,I));
    ClipText(C,12,148,"Recent attempts (newest first)");
    for(J=0;J<Clamp(Store.CompletedCount,0,64) && N<4;J++)
        if(Store.GroupName(J)==Store.GroupName(Idx)) {ClipText(C,12,174+20*N,Store.Attempt(J));N++;}
}
function Notify(UWindowDialogControl B,byte E) {Super.Notify(B,E);if(E==DE_Click && B==Back) ParentWindow.Close();}
