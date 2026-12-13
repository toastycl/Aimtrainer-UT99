// Real viewport/UWindow regression: Entry -> selected weapon -> round -> result -> click.
class UTATClientTest extends Info;
var UTATGame G;
var UTATPlayer P;
var WindowConsole WC;
var UTATWindow W;
var UTATPanel Panel;
var UTATAboutWindow AboutWindow;
var UTATAboutPanel AboutPanel;
var UTATHistoryWindow HistoryWindow;
var UTATHistoryPanel HistoryPanel;
var int Stage, Failures, FinishedShots;
var float Age;
var vector PreviousAnchor, PreviousTarget;
function Check(bool Condition,string Message)
{
    if(Condition) Log("PASS "$Message,'UTATClientTest');
    else { Failures++; Log("FAIL "$Message,'UTATClientTest'); }
}
function PostBeginPlay() { Super.PostBeginPlay(); G=UTATGame(Level.Game); }
function FindPanel()
{
    W=UTATWindow(WC.Root.FindChildWindow(class'UTATWindow',True));
    if(W!=None) Panel=UTATPanel(W.ClientArea);
}
function Tick(float Delta)
{
    Age+=Delta/FMax(0.01,Level.TimeDilation);
    if(Stage==0)
    {
        foreach AllActors(class'UTATPlayer',P)
            if(P.Player!=None && Viewport(P.Player)!=None) break;
        if(P==None || P.Player==None || Age<1.0) return;
        WC=WindowConsole(P.Player.Console);
        if(WC==None) return;
        if(WC.Root==None) { P.ShowTrainingPanel(); return; }
        P.ShowTrainingPanel(); FindPanel();
        if(Panel==None) { Check(False,"controls exist"); ConsoleCommand("exit"); return; }
        Panel.WeaponControl.SetSelectedIndex(1); Panel.DurationControl.SetSelectedIndex(1);
        Panel.ExerciseControl.SetSelectedIndex(4);Panel.HitSoundControl.SetSelectedIndex(1);Panel.DistanceControl.SetSelectedIndex(3);Panel.SizeControl.SetSelectedIndex(2);
        Panel.Notify(Panel.HistoryButton,Panel.DE_Click);
        HistoryWindow=UTATHistoryWindow(WC.Root.FindChildWindow(class'UTATHistoryWindow',True));
        Check(HistoryWindow!=None,"round history opens inside native UT setup");
        if(HistoryWindow!=None)
        {
            HistoryPanel=UTATHistoryPanel(HistoryWindow.ClientArea);
            HistoryPanel.Notify(HistoryPanel.NextButton,HistoryPanel.DE_Click);
            Check(HistoryPanel.Page==0 || HistoryPanel.Store.HistoryCount>3,"history pagination respects available entries");
            HistoryPanel.Notify(HistoryPanel.BackButton,HistoryPanel.DE_Click);
        }
        Check(Panel.ExerciseControl.GetSelectedIndex()==4 && Panel.DistanceControl.GetSelectedIndex()==3 && Panel.SizeControl.GetSelectedIndex()==2,"history preserves mixed/distance/size selection");
        Panel.Notify(Panel.AboutButton,Panel.DE_Click);
        AboutWindow=UTATAboutWindow(WC.Root.FindChildWindow(class'UTATAboutWindow',True));
        Check(AboutWindow!=None && class'UTATAboutInfo'.static.AuthorText()=="Created by ToastyCL","About opens with ToastyCL credit and build information");
        if(AboutWindow!=None)
        {
            AboutPanel=UTATAboutPanel(AboutWindow.ClientArea);
            AboutPanel.Notify(AboutPanel.CloseButton,AboutPanel.DE_Click);
        }
        Check(Panel.WeaponControl.GetSelectedIndex()==1 && Panel.DurationControl.GetSelectedIndex()==1,"closing About preserves selected weapon and duration");
        if(!(string(Level.Outer.Name)~="DM-UTAT-Room"))
        {
            Panel.WeaponControl.SetSelectedIndex(1); Panel.DurationControl.SetSelectedIndex(1);
            Log("ENTRY_START: selected Sniper and 30 seconds through the only Start button",'UTATClientTest');
            Stage=99; Panel.Notify(Panel.StartButton,Panel.DE_Click); return;
        }
        if(G.AutoStartCheck)
        {
            Check(G.Running && G.WeaponIndex==1 && P.Weapon.IsA('SniperRifle'),"one Start button keeps selected Sniper across room travel");
            Check(G.ExerciseMode==4 && G.DistanceMode==3 && G.SizeMode==2 && !G.bSessionHitSound,"mixed, distance, size and disabled hit sound survive room travel");
            Check(G.SessionDuration==30,"selected duration survives room travel");
            G.FinishSession(False); P.ShowTrainingPanel(); FindPanel();
        }
        Check(Level.NetMode==NM_Standalone,"real standalone viewport is active");
        Check(G.NumBots==0 && !G.bRequireReady && P.Health>0,"combat bots and warmup remain disabled");
        Panel.WeaponControl.SetSelectedIndex(1); Panel.ExerciseControl.SetSelectedIndex(0);
        Panel.DurationControl.SetSelectedIndex(1);Panel.DistanceControl.SetSelectedIndex(0);Panel.SizeControl.SetSelectedIndex(0);Panel.HitSoundControl.SetSelectedIndex(0);
        Panel.Notify(Panel.StartButton,Panel.DE_Click);
        Check(G.Running && G.SessionDuration==30 && G.WeaponIndex==1 && G.bSessionHitSound,"Start uses selected weapon and 30-second duration");
        Check(Level.Pauser=="" && !WC.bUWindowActive,"Start resumes world");
        PreviousAnchor=G.Anchor;
        Age=0; Stage=1;
    }
    else if(Stage==1 && Age>1.0)
    {
        Check(G.RoundElapsed>0.5,"round clock advances");
        P.Weapon.GotoState('Idle'); P.bFire=1; P.Fire(0);
        P.ShowTrainingPanel(); FindPanel(); Panel.Notify(Panel.FinishButton,Panel.DE_Click);
        FinishedShots=G.Shots;
        Check(!G.Running && G.HasResult && !G.ResultsDismissed,"manual finish stores results over the room");
        Check(!WC.bUWindowActive && Level.Pauser=="","manual finish does not open selection menu");
        Check(P.bFire==0 && P.bAltFire==0,"held fire is cleared at finish");
        P.Fire(0);
        Check(!WC.bUWindowActive && G.Shots==FinishedShots,"finish-frame fire cannot skip results or add a shot");
        Age=0; Stage=2;
    }
    else if(Stage==2 && Age>0.4)
    {
        P.Fire(0); FindPanel();
        Check(WC.bUWindowActive && G.ResultsDismissed,"fresh fire acknowledges result and opens selector");
        Check(G.Shots==FinishedShots,"acknowledgement does not fire weapon or alter accuracy");
        Panel.DurationControl.SetSelectedIndex(1); Panel.Notify(Panel.StartButton,Panel.DE_Click);
        Check(G.Running && G.Shots==0 && !G.HasResult,"replay clears counters");
        Check(VSize(G.Anchor-PreviousAnchor)>=160,"new round chooses a different safe trainee start");
        PreviousTarget=G.Targets[0].HomePosition;
        G.ActiveShot=G.NewShot();
        G.Targets[0].TakeDamage(1000,P,G.Targets[0].Location,vect(0,0,0),'shot');
        G.ActiveShot=None; Age=0; Stage=3;
    }
    else if(Stage==3 && Age>1.0)
    {
        Check(!G.Targets[0].bHidden && G.Targets[0].Health==100,"eliminated target respawns");
        Check(VSize(G.Targets[0].HomePosition-PreviousTarget)>=180,"target respawns at a different random point");
        Check(VSize(G.Targets[0].Location-P.Location)>=700,"respawn stays away from trainee");
        Stage=4;
    }
    else if(Stage==4 && !G.Running)
    {
        Check(G.HasResult && G.LastComplete && G.LastElapsed==30,"timed round finishes at selected duration");
        Check(!WC.bUWindowActive && !G.ResultsDismissed,"timed result stays on screen without menu");
        Age=0; Stage=5;
    }
    else if(Stage==5 && Age>0.4)
    {
        Check(UTATHUD(P.myHUD)!=None && G.HasResult,"result HUD stays available");
        FinishedShots=G.Shots; P.Fire(0);
        Check(WC.bUWindowActive && G.Shots==FinishedShots,"post-timer fire opens selector without shooting");
        Panel.Notify(Panel.HistoryButton,Panel.DE_Click);
        HistoryWindow=UTATHistoryWindow(WC.Root.FindChildWindow(class'UTATHistoryWindow',True));
        if(HistoryWindow==None) {Check(False,"history window available after completed round");ConsoleCommand("exit");Stage=99;return;}
        HistoryPanel=UTATHistoryPanel(HistoryWindow.ClientArea);
        Age=0;Stage=6;
    }
    else if(Stage==6 && Age>0.4)
    {
        Check(HistoryPanel.Painted && HistoryPanel.Store.HistoryCount>0,"history renders saved rounds in native viewport");
        HistoryPanel.Notify(HistoryPanel.NextButton,HistoryPanel.DE_Click);
        HistoryPanel.Painted=False;Age=0;Stage=7;
    }
    else if(Stage==7 && Age>0.4)
    {
        Check(HistoryPanel.Painted,"history pagination renders without leaving setup");
        HistoryPanel.Notify(HistoryPanel.BackButton,HistoryPanel.DE_Click);
        Check(WC.bUWindowActive && Panel.DurationControl.GetSelectedIndex()==1,"closing history preserves setup after results");
        FindPanel();CheckComparison();
        Log("DONE failures="$Failures,'UTATClientTest'); ConsoleCommand("exit"); Stage=99;
    }
}
function CheckComparison()
{
    local UTATComparePanel D;
    local UTATProgressPanel Progress;
    local int I,N;
    local float Previous;
    local vector Routes[4];
    Previous=P.MouseSensitivity;
    Panel.Notify(Panel.ProgressButton,Panel.DE_Click);
    Progress=UTATProgressPanel(UTATProgressWindow(WC.Root.FindChildWindow(class'UTATProgressWindow',True)).ClientArea);
    Check(Progress!=None && Progress.Store.CompletedCount>0,"progress opens with completed timed rounds");
    Progress.Notify(Progress.Back,Progress.DE_Click);
    Panel.ExerciseControl.SetSelectedIndex(4);
    Panel.Notify(Panel.CompareButton,Panel.DE_Click);
    D=UTATComparePanel(UTATCompareWindow(WC.Root.FindChildWindow(class'UTATCompareWindow',True)).ClientArea);
    D.A.SetValue("1.8");D.B.SetValue("1.8");D.Notify(D.Start,D.DE_Click);
    Check(!G.Running && D.Status!="","comparison rejects identical sensitivities");
    D.B.SetValue("2.0");D.DPI.SetValue("800");D.Notify(D.Start,D.DE_Click);
    for(I=0;I<4;I++) {
        Check(G.Running && G.AB.Active && G.AB.Leg==I && Abs(P.MouseSensitivity-G.AB.Sens(I))<0.001,"A/B leg applies selected sensitivity");
        if(!G.Running) return;
        G.UpdateRound(0.4*Level.TimeDilation);Routes[I]=G.Targets[1].Location;
        G.Shots=10;G.Hits=I+4;G.FireMask=1;
        G.UpdateRound(31*Level.TimeDilation);
        Check(!G.Running && Abs(P.MouseSensitivity-Previous)<0.001,"sensitivity restored on result");
        if(I<3) {G.ResultsAt=Level.TimeSeconds-1;P.Fire(0);}
    }
    Check(VSize(Routes[0]-Routes[1])<0.01 && VSize(Routes[2]-Routes[3])<0.01 && VSize(Routes[0]-Routes[2])>1,"A/B pairs share phase and second route differs");
    Check(G.AB.Finished && !G.AB.Active && G.AB.Metric(0,3)=="55% / 11" && G.AB.DPI==800,"comparison preserves four scores and weighted rate");
    G.StartAB(P,1.8,2,0);N=P.Settings.CompletedCount;P.AimStop();
    Check(!G.Running && !G.AB.Active && P.MouseSensitivity==Previous && P.Settings.CompletedCount==N,"cancel restores sensitivity and excludes partial from progress");
    P.ShowTrainingPanel();FindPanel();Panel.ExerciseControl.SetSelectedIndex(0);
    Panel.Notify(Panel.RepeatButton,Panel.DE_Click);
    Check(G.Running && G.AB==None && G.ExerciseMode==4 && G.SessionDuration==30,"repeat restores the actual last exercise in normal practice");
    P.AimStop();
}
defaultproperties
{
    bHidden=True
    bAlwaysTick=True
}
