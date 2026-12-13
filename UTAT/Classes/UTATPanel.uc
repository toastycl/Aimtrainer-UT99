class UTATPanel extends UWindowDialogClientWindow;
var UWindowComboControl WeaponControl,ExerciseControl,DurationControl,DistanceControl,SizeControl,HitSoundControl;
var UWindowSmallButton StartButton,FinishButton,CancelButton,AboutButton,HistoryButton;
var UWindowSmallButton CompareButton,RepeatButton,ProgressButton;
var float StartA,StartB;
var int StartDPI;
var string Status;
var bool Initializing;
var UTATPlayer P;
function UWindowComboControl AddChoice(float Y,string Caption)
{
    local UWindowComboControl B;
    B=UWindowComboControl(CreateControl(class'UWindowComboControl',16,Y,392,22));
    B.SetText(Caption);B.SetEditable(False);return B;
}
function UWindowSmallButton AddButton(float X,float Y,float W,string Caption)
{
    local UWindowSmallButton B;
    B=UWindowSmallButton(CreateControl(class'UWindowSmallButton',X,Y,W,24));
    B.SetText(Caption);return B;
}
function Created()
{
    local int I;
    local UTATStore Pref;
    Super.Created();Initializing=True;P=UTATPlayer(GetPlayerOwner());
    WeaponControl=AddChoice(52,"Weapon");
    for(I=0;I<11;I++) WeaponControl.AddItem(class'UTATWeaponCatalog'.static.Label(I));
    ExerciseControl=AddChoice(84,"Targets");
    for(I=0;I<5;I++) ExerciseControl.AddItem(class'UTATTrainingOptions'.static.Exercise(I));
    DistanceControl=AddChoice(116,"Distance");
    for(I=0;I<4;I++) DistanceControl.AddItem(class'UTATTrainingOptions'.static.Distance(I));
    SizeControl=AddChoice(148,"Target size");
    for(I=0;I<3;I++) SizeControl.AddItem(class'UTATTrainingOptions'.static.Size(I));
    DistanceControl.SetSelectedIndex(0);SizeControl.SetSelectedIndex(0);
    DurationControl=AddChoice(180,"Round");
    DurationControl.AddItem("60 seconds","60");DurationControl.AddItem("30 seconds","30");
    DurationControl.AddItem("120 seconds","120");DurationControl.AddItem("Free practice","0");
    HitSoundControl=AddChoice(212,"Hit sound");
    HitSoundControl.AddItem("On","1");HitSoundControl.AddItem("Off","0");
    Pref=new(None) class'UTATStore';
    HitSoundControl.SetSelectedIndex(0);if(!Pref.bHitSound) HitSoundControl.SetSelectedIndex(1);
    WeaponControl.SetSelectedIndex(0);ExerciseControl.SetSelectedIndex(0);DurationControl.SetSelectedIndex(0);
    if(P!=None)
    {
        P.EnsureSettings();WeaponControl.SetSelectedIndex(P.Settings.WeaponIndex);
        HitSoundControl.SetSelectedIndex(0);if(!P.Settings.bHitSound) HitSoundControl.SetSelectedIndex(1);
        ExerciseControl.SetSelectedIndex(P.Settings.Exercise);
        DistanceControl.SetSelectedIndex(P.Settings.TargetDistance);SizeControl.SetSelectedIndex(P.Settings.TargetSize);
        if(P.Settings.Duration==0) DurationControl.SetSelectedIndex(3);
        else if(P.Settings.Duration==30) DurationControl.SetSelectedIndex(1);
        else if(P.Settings.Duration==120) DurationControl.SetSelectedIndex(2);
    }
    StartButton=AddButton(16,244,190,"Start training");
    CompareButton=AddButton(218,244,190,"Compare sensitivities");
    RepeatButton=AddButton(16,300,190,"Repeat last exercise");
    ProgressButton=AddButton(218,300,190,"My progress");
    FinishButton=AddButton(16,272,190,"Finish round");CancelButton=AddButton(218,272,190,"Cancel round");
    AboutButton=AddButton(16,356,190,"About / Credits");
    HistoryButton=AddButton(218,356,190,"Round history");Initializing=False;
}
function Paint(Canvas C,float X,float Y)
{
    local UTATGame G;
    Super.Paint(C,X,Y);P=UTATPlayer(GetPlayerOwner());
    C.Font=Root.Fonts[F_Normal];C.DrawColor.R=20;C.DrawColor.G=20;C.DrawColor.B=20;
    ClipText(C,16,12,"UT99 AIMTRAINER / choose your training");
    ClipText(C,16,32,"Select your weapon and press Start training.");
    if(P!=None) G=UTATGame(P.Level.Game);
    FinishButton.bDisabled=G==None || !G.Running;
    CancelButton.bDisabled=G==None || (!G.Running && (G.AB==None || !G.AB.Active));
    StartButton.bDisabled=G!=None && (G.Running || (G.AB!=None && G.AB.Active));
    CompareButton.bDisabled=StartButton.bDisabled;RepeatButton.bDisabled=StartButton.bDisabled;
    ClipText(C,16,332,Status);
}
function Notify(UWindowDialogControl C,byte E)
{
    local int Weapon,Exercise,Duration,Distance,Size,HitSound;
    local UTATCompareWindow W;
    local UTATStore Pref;
    local string URL;
    local UTATGame G;
    Super.Notify(C,E);if(Initializing || E!=DE_Click) return;
    P=UTATPlayer(GetPlayerOwner());if(P!=None) G=UTATGame(P.Level.Game);
    if(C==AboutButton) {Root.CreateWindow(class'UTATAboutWindow',60,60,440,390,,True);return;}
    if(C==HistoryButton) {Root.CreateWindow(class'UTATHistoryWindow',20,20,600,420,,True);return;}
    if(C==ProgressButton) {Root.CreateWindow(class'UTATProgressWindow',25,25,530,350,,True);return;}
    if(C==CompareButton)
    {
        if(int(DurationControl.GetValue2())==0) {Status="Choose a timed round to compare sensitivities.";return;}
        W=UTATCompareWindow(Root.CreateWindow(class'UTATCompareWindow',35,35,420,290,,True));
        UTATComparePanel(W.ClientArea).Setup=Self;return;
    }
    if(C==RepeatButton)
    {
        Pref=new(None) class'UTATStore';
        if(!Pref.HasRepeat) {Status="Finish a round in this version to enable repeat.";return;}
        WeaponControl.SetSelectedIndex(Pref.RepeatWeapon);ExerciseControl.SetSelectedIndex(Pref.RepeatExercise);
        SizeControl.SetSelectedIndex(Pref.RepeatSize);DistanceControl.SetSelectedIndex(Pref.RepeatDistance);
        DurationControl.SetSelectedIndex(0);
        if(Pref.RepeatSeconds==30) DurationControl.SetSelectedIndex(1);
        if(Pref.RepeatSeconds==120) DurationControl.SetSelectedIndex(2);
        if(Pref.RepeatSeconds==0) DurationControl.SetSelectedIndex(3);
    }
    if(C==StartButton || C==RepeatButton)
    {
        if(G!=None && G.Running) return;
        Weapon=Max(0,WeaponControl.GetSelectedIndex());Exercise=Max(0,ExerciseControl.GetSelectedIndex());
        Distance=Max(0,DistanceControl.GetSelectedIndex());Size=Max(0,SizeControl.GetSelectedIndex());
        HitSound=int(HitSoundControl.GetValue2());
        Duration=int(DurationControl.GetValue2());if(DurationControl.GetValue2()=="") Duration=60;
        if(C==RepeatButton) Duration=Pref.RepeatSeconds;
        if(P==None || !(string(P.Level.Outer.Name)~="DM-UTAT-Room"))
        {
            URL="DM-UTAT-Room?Game=UTAT.UTATGame?Mutator=?AutoStart=1?LabWeapon="$Weapon$"?LabExercise="$Exercise$"?LabSeconds="$Duration$"?LabDistance="$Distance$"?LabSize="$Size$"?LabHitSound="$HitSound;
            if(StartA>0) URL=URL$"?SensA="$StartA$"?SensB="$StartB$"?DPI="$StartDPI;
            if(G!=None && G.ClientTest) URL=URL$"?ClientTest=1?AutoStartCheck=1";
            GetPlayerOwner().ClientTravel(URL,TRAVEL_Absolute,False);
            ParentWindow.Close();Root.Console.CloseUWindow();return;
        }
        P.AimWeapon(Weapon);P.AimExercise(Exercise);P.AimDuration(Duration);P.AimDistance(Distance);P.AimSize(Size);P.AimHitSound(HitSound);
        if(StartA>0) {G.StartAB(P,StartA,StartB,StartDPI);StartA=0;} else P.AimStart();
        ParentWindow.Close();P.ResumeTraining();
    }
    else if(P!=None && C==FinishButton) P.AimFinish();
    else if(P!=None && C==CancelButton) P.AimStop();
}
