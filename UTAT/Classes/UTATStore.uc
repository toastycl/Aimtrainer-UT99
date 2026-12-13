// Only this object saves configuration. Player settings are applied in memory.
class UTATStore extends Object config(UTAT);

struct AimProfile
{
    var bool Saved;
    var float Sensitivity;
    var bool NoSmoothing;
    var bool MaxSmoothing;
    var float SmoothThreshold;
};
var config AimProfile Profiles[3];
var config int ActiveProfile;
var config int Exercise; // 0 static, 1 strafe, 2 evasive, 3 aerial, 4 mixed
var config bool bHitSound;
var config int WeaponIndex;
var config int Duration;
var config int TargetDistance,TargetSize;
struct RoundEntry
{
    var string Weapon,Exercise,Distance,Size,FireStyle;
    var int Seconds,Elapsed,Shots,Hits,Kills;
    var float Sensitivity,BeamActive,BeamContact,FOV;
    var bool MatchedRoute;
    var bool Complete,NoSmoothing,MaxSmoothing;
    var float SmoothThreshold;
};
var config RoundEntry History[10];
var config RoundEntry Completed[64];
var config int CompletedCount;
var config bool HasRepeat;
var config int RepeatWeapon,RepeatExercise,RepeatDistance,RepeatSize,RepeatSeconds;
var config int HistoryCount;
var config string LastResult;
function string Attempt(int I)
{
    local string A;
    A="--";if(Completed[I].Shots>0) A=int(100.0*Completed[I].Hits/Completed[I].Shots)$"%";
    if(Completed[I].BeamActive>0) A=A$" | beam "$int(100*Completed[I].BeamContact/Completed[I].BeamActive)$"%";
    return "Sens "$Completed[I].Sensitivity$" | accuracy "$A$" | hits/min "$int(60.0*Completed[I].Hits/FMax(1,Completed[I].Elapsed));
}
function string GroupName(int I)
{
    local string Kind;
    if(Completed[I].MatchedRoute) Kind="paired";else Kind="random";
    return Completed[I].Weapon$" / "$Completed[I].Exercise$" / "$Completed[I].Distance$" / "$Completed[I].Size$" / "$Completed[I].Seconds$"s / "$Completed[I].FireStyle$" / "$Kind;
}
function string ProgressLine(int I,int Line)
{
    local int J,N,M,Bn;
    local float Val,Total,Low,High,Rate,BTotal;
    local string K;
    K=GroupName(I);
    for(J=0;J<Clamp(CompletedCount,0,64);J++)
    {
        if(GroupName(J)!=K) continue;
        N++;Rate+=60.0*Completed[J].Hits/FMax(1,Completed[J].Elapsed);
        if(Completed[J].Shots>0) {
            Val=100.0*Completed[J].Hits/Completed[J].Shots;
            if(M==0) {Low=Val;High=Val;}
            Low=FMin(Low,Val);High=FMax(High,Val);Total+=Val;M++;
        }
        if(Completed[J].BeamActive>0) {BTotal+=100*Completed[J].BeamContact/Completed[J].BeamActive;Bn++;}
    }
    if(Line==0) return N$" completed rounds | Avg hits/min: "$int(Rate/Max(1,N));
    if(Line==1) {
        if(M==0) return "Accuracy: -- (no emitted units)";
        return "Avg accuracy: "$int(Total/M)$"% | Best: "$int(High)$"% | Range: "$int(Low)$"-"$int(High)$"%";
    }
    if(Bn>0) return "Avg beam contact: "$int(BTotal/Bn)$"% ("$Bn$" rounds)";
    return "";
}
// Keep large config arrays inside their owner (UE1 context bytecode has a 255-byte limit).
function string HistoryLine(int Index,int Line)
{
    local string Metric,Status;
    Index=Clamp(Index,0,9);
    if(Line==0)
    {
        Metric="No emissions";
        if(History[Index].Shots==0 && History[Index].BeamActive>0) Metric="Acc n/a";
        if(History[Index].Shots>0) Metric="Acc "$(100*History[Index].Hits/History[Index].Shots)$"%";
        if(History[Index].BeamActive>0) Metric=Metric$" | Beam "$int(100*History[Index].BeamContact/History[Index].BeamActive)$"%";
        return "#"$(Index+1)$" "$History[Index].Weapon$" | sens "$Left(string(History[Index].Sensitivity),6)$" | "$Metric$" | kills "$History[Index].Kills;
    }
    if(Line==1)
    {
        Status="partial";if(History[Index].Complete) Status="complete";
        return History[Index].Exercise$" | "$History[Index].Distance$" | "$History[Index].Size$" | "$History[Index].Elapsed$"/"$History[Index].Seconds$"s (0=free) | "$Status;
    }
    if(Line==2) return History[Index].FireStyle$" | units "$History[Index].Hits$"/"$History[Index].Shots$" | FOV "$int(History[Index].FOV)$" | noSmooth "$History[Index].NoSmoothing;
    return "maxSmooth "$History[Index].MaxSmoothing$" | threshold "$History[Index].SmoothThreshold;
}
function AddRound(UTATGame G,UTATPlayer P)
{
    local int I;
    if(CompletedCount==0)
        for(I=0;I<Clamp(HistoryCount,0,10);I++)
            if(History[I].Complete && History[I].Seconds>0) {Completed[CompletedCount]=History[I];CompletedCount++;}
    HasRepeat=True;RepeatWeapon=G.WeaponIndex;RepeatExercise=G.ExerciseMode;RepeatSize=G.SizeMode;
    RepeatDistance=G.DistanceMode;RepeatSeconds=G.SessionDuration;
    for(I=9;I>0;I--) History[I]=History[I-1];
    History[0].Weapon=class'UTATGame'.static.WeaponLabel(G.WeaponIndex);
    History[0].Exercise=class'UTATTrainingOptions'.static.Exercise(G.ExerciseMode);
    History[0].Distance=class'UTATTrainingOptions'.static.Distance(G.DistanceMode);
    History[0].Size=class'UTATTrainingOptions'.static.Size(G.SizeMode);
    History[0].FireStyle="none";
    if(G.FireMask==1) History[0].FireStyle="primary";
    else if(G.FireMask==2) History[0].FireStyle="secondary";
    else if(G.FireMask==3) History[0].FireStyle="mixed";
    History[0].Seconds=G.SessionDuration;History[0].Elapsed=int(G.LastElapsed);
    History[0].Shots=G.Shots;History[0].Hits=G.Hits;History[0].Kills=G.Eliminations;
    History[0].Sensitivity=P.MouseSensitivity;History[0].FOV=G.SessionFOV;
    History[0].NoSmoothing=P.bNoMouseSmoothing;History[0].MaxSmoothing=P.bMaxMouseSmoothing;
    History[0].SmoothThreshold=P.MouseSmoothThreshold;
    History[0].BeamActive=G.BeamActive;History[0].BeamContact=G.BeamContact;
    History[0].Complete=G.LastComplete;
    History[0].MatchedRoute=G.AB!=None && G.AB.Active;
    if(G.LastComplete && G.SessionDuration>0) {
        for(I=Min(63,CompletedCount);I>0;I--) Completed[I]=Completed[I-1];
        Completed[0]=History[0];CompletedCount=Clamp(CompletedCount+1,1,64);
    }
    HistoryCount=Min(10,Max(0,HistoryCount)+1);SaveConfig();
}
// Legacy network settings are ignored; local play has no external helper.

defaultproperties
{
    Duration=60
    bHitSound=True
}
