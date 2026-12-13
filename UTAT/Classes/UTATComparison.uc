// One visit, four timed rounds. Routes depend on elapsed play time, not frame count or kills.
class UTATComparison extends Object;
var int Leg,Seed,DPI;
var float SensA,SensB,Original;
var int Hits[4],Shots[4],Styles[4];
var float Seconds[4],Contact[4],Beam[4];
var bool Active,Finished;
function bool IsB(int N) {return N==1 || N==2;}
function string Label(int N) {if(IsB(N)) return "B";return "A";}
function float Sens(int N) {if(IsB(N)) return SensB;return SensA;}
function vector Position(int Slot,int Exercise,int Distance,float Height,float Age)
{
    local vector V;
    local int Route;
    local float Phase,D;
    Route=(Seed+32771*(Leg/2)) & 65535;
    Phase=6.283185*(float(Route)/65536)+Slot*1.8;
    if(Distance==0) Distance=1+((Slot+Route)%3);
    if(Distance==1) D=800;
    else if(Distance==2) D=1275;
    else D=1900;
    V.X=-1100+D;V.Y=(Slot-1)*300+60*Sin(Phase);V.Z=Height+1;
    if(Exercise==4)
    {
        // Wider lanes keep all three moving targets distinct during mixed paired routes.
        V.Y=(Slot-1)*420+35*Sin(Phase);
        return V+class'UTATTrainingOptions'.static.MixedOffset(Route,Slot,Age);
    }
    if(Exercise>0) V.Y+=95*Sin(2*Age+Phase);
    if(Exercise==2)
    {
        V.Y+=26*Sin(5*Age+Phase);V.Z+=125*FMax(0,Sin(Age*2.7+Phase));
    }
    if(Exercise==3)
    {
        V.X+=50*Sin(1.6*Age+Phase);V.Z=390+170*Sin(1.3*Age+Phase);
    }
    return V;
}
function Record(UTATGame G)
{
    Hits[Leg]=G.Hits;Shots[Leg]=G.Shots;Styles[Leg]=G.FireMask;Seconds[Leg]=G.LastElapsed;
    Beam[Leg]=G.BeamActive;Contact[Leg]=G.BeamContact;
}
function string Metric(int First,int Second)
{
    local int H,S;
    local float T,B,C;
    local string Acc;
    H=Hits[First];S=Shots[First];T=Seconds[First];B=Beam[First];C=Contact[First];
    if(Second>=0) {H+=Hits[Second];S+=Shots[Second];T+=Seconds[Second];B+=Beam[Second];C+=Contact[Second];}
    Acc="--";if(S>0) Acc=string(int(100.0*H/S))$"%";
    Acc=Acc$" / "$int(60*H/FMax(0.01,T));
    if(B>0) Acc=Acc$" / "$int(100*C/B)$"%";
    return Acc;
}
