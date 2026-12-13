// Labels and geometry shared by setup, results, history and native checks.
class UTATTrainingOptions extends Object;
static function string Exercise(int Mode)
{
    switch(Mode) {case 1:return "Lateral strafe";case 2:return "Evasive / jumps";case 3:return "Random aerial";case 4:return "Mixed random";}
    return "Static";
}
static function string Distance(int Mode)
{
    switch(Mode) {case 1:return "Close";case 2:return "Medium";case 3:return "Far";}
    return "Mixed distance";
}
static function string Size(int Mode)
{
    switch(Mode) {case 1:return "Small";case 2:return "Large";}
    return "Normal";
}
static function float Scale(int Mode)
{
    switch(Mode) {case 1:return 0.6;case 2:return 1.4;}
    return 1.0;
}
static function float MinDistance(int Mode)
{
    switch(Mode) {case 2:return 1150;case 3:return 1750;}
    return 700;
}
static function float MaxDistance(int Mode)
{
    switch(Mode) {case 1:return 1050;case 2:return 1550;case 3:return 2300;}
    return 2700;
}

// Cycle through a different seeded permutation of the three moving styles per block.
// Smooth interpolation at transitions prevents teleporting from ground to air.
static function int MixedStyle(int Seed,int Slot,int Segment)
{
    local int RouteSeed,Offset,Direction;
    RouteSeed=(Seed+Slot*8191+(Segment/3)*7919) & 65535;
    Offset=int(3*class'UTATSpawnPlanner'.static.Unit(RouteSeed));
    Direction=1;
    if(class'UTATSpawnPlanner'.static.Unit(RouteSeed)<0.5) Direction=2;
    return 1+((Offset+Direction*(Segment%3))%3);
}
static function vector StyleOffset(int Style,float Age,float Phase)
{
    local vector P;
    P.Y=95*Sin(2*Age+Phase);
    if(Style==2)
    {
        P.X=45*Sin(3.8*Age+Phase);
        P.Y+=25*Sin(5*Age+Phase);
        P.Z=140*FMax(0,Sin(3.4*Age+Phase));
    }
    else if(Style==3)
    {
        P.X=55*Sin(1.6*Age+Phase);
        P.Z=300+165*Sin(1.3*Age+Phase);
    }
    return P;
}
static function vector MixedOffset(int Seed,int Slot,float Age)
{
    local int Segment;
    local float Phase,Span,Blend;
    local vector Before,After;
    Age=FMax(0,Age);
    Phase=6.283185*float(Seed & 65535)/65536+Slot*1.8;
    Span=3.1+0.7*float((Seed+Slot*137)%17)/16;
    Segment=int(Age/Span);
    After=StyleOffset(MixedStyle(Seed,Slot,Segment),Age,Phase);
    if(Segment==0) return After;
    Blend=FMin(1,(Age-Segment*Span)/0.8);
    Blend=Blend*Blend*(3-2*Blend);
    Before=StyleOffset(MixedStyle(Seed,Slot,Segment-1),Age,Phase);
    return Before+(After-Before)*Blend;
}
