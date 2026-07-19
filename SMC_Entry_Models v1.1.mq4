#property strict
#property indicator_chart_window
#property indicator_buffers 8
#property indicator_color1 Lime
#property indicator_color2 Red
#property indicator_color3 Aqua
#property indicator_color4 Orange
#property indicator_color5 DeepSkyBlue
#property indicator_color6 Magenta
#property indicator_color7 Gold
#property indicator_color8 Crimson
#property indicator_width1 2
#property indicator_width2 2
#property indicator_width3 2
#property indicator_width4 2
#property indicator_width5 2
#property indicator_width6 2
#property indicator_width7 2
#property indicator_width8 2

input ENUM_TIMEFRAMES InpHigherTF = PERIOD_M15;
input int InpSwingStrength = 3;
input int InpHTFLookback = 60;
input int InpSignalLookback = 45;
input int InpRetestWindow = 8;
input double InpMinDisplacementPoints = 80.0;
input double InpZoneTolerancePoints = 20.0;
input double InpIFCBodyRatio = 0.35;
input bool InpUseWickForBlocks = true;
input bool InpShowScheme1 = true;
input bool InpShowScheme2 = true;
input bool InpShowScheme3 = true;
input bool InpShowScheme4 = true;
input bool InpShowScheme5 = true;
input bool InpShowSignalArrows = true;
input bool InpOnlyCoreVideoElements = false;
input bool InpApplyChartTheme = true;
input int InpVisualLookbackBars = 180;
input bool InpShowPOIZone = true;
input bool InpShowOrderBlockZone = true;
input bool InpShowFVGZone = true;
input bool InpShowChoCh = true;
input bool InpShowBoS = true;
input bool InpShowIDM = true;
input bool InpShowEntryLabels = true;
input bool InpShowEntryPatternFrame = true;
input bool InpShowStructureCircles = true;
input int InpStructureCircleOuterSize = 6;
input int InpStructureCircleInnerSize = 3;
input int InpStructureTextSize = 8;
input int InpStructureLineWidth = 1;
input int InpZoneBorderWidth = 1;
input color InpFVGColor = clrGoldenrod;
input color InpBullStructureColor = clrTurquoise;
input color InpBearStructureColor = clrTomato;
input color InpSweepColor = clrSilver;
input color InpConflictColor = clrRoyalBlue;
input color InpPOIColor = clrDarkSlateBlue;
input color InpBlockColor = clrSandyBrown;
input color InpIFCColor = clrDimGray;
input color InpPatternFrameColor = clrSlateGray;
input color InpChartBackground = C'7,14,31';
input color InpChartForeground = clrWhiteSmoke;
input color InpBullCandleColor = clrWhiteSmoke;
input color InpBearCandleColor = clrDodgerBlue;

double BuyScheme1[];
double SellScheme1[];
double BuyScheme2[];
double SellScheme2[];
double BuyScheme3[];
double SellScheme3[];
double BuyScheme4[];
double SellScheme4[];

double g_pointValue = 0.0;
string g_objectPrefix = "SMC_EM_";

struct StructureBreak
{
   int shift;
   double level;
};

struct ZoneInfo
{
   int shift;
   double low;
   double high;
   bool exists;
};

int OnInit()
{
   IndicatorShortName("SMC Entry Models (PDF -> MT4)");

   SetIndexStyle(0, (InpShowSignalArrows ? DRAW_ARROW : DRAW_NONE));
   SetIndexArrow(0, 233);
   SetIndexBuffer(0, BuyScheme1);
   SetIndexLabel(0, "Scheme1 Buy");

   SetIndexStyle(1, (InpShowSignalArrows ? DRAW_ARROW : DRAW_NONE));
   SetIndexArrow(1, 234);
   SetIndexBuffer(1, SellScheme1);
   SetIndexLabel(1, "Scheme1 Sell");

   SetIndexStyle(2, (InpShowSignalArrows ? DRAW_ARROW : DRAW_NONE));
   SetIndexArrow(2, 233);
   SetIndexBuffer(2, BuyScheme2);
   SetIndexLabel(2, "Scheme2 Buy");

   SetIndexStyle(3, (InpShowSignalArrows ? DRAW_ARROW : DRAW_NONE));
   SetIndexArrow(3, 234);
   SetIndexBuffer(3, SellScheme2);
   SetIndexLabel(3, "Scheme2 Sell");

   SetIndexStyle(4, (InpShowSignalArrows ? DRAW_ARROW : DRAW_NONE));
   SetIndexArrow(4, 233);
   SetIndexBuffer(4, BuyScheme3);
   SetIndexLabel(4, "Scheme3 Buy");

   SetIndexStyle(5, (InpShowSignalArrows ? DRAW_ARROW : DRAW_NONE));
   SetIndexArrow(5, 234);
   SetIndexBuffer(5, SellScheme3);
   SetIndexLabel(5, "Scheme3 Sell");

   SetIndexStyle(6, (InpShowSignalArrows ? DRAW_ARROW : DRAW_NONE));
   SetIndexArrow(6, 233);
   SetIndexBuffer(6, BuyScheme4);
   SetIndexLabel(6, "Scheme4 Buy");

   SetIndexStyle(7, (InpShowSignalArrows ? DRAW_ARROW : DRAW_NONE));
   SetIndexArrow(7, 234);
   SetIndexBuffer(7, SellScheme4);
   SetIndexLabel(7, "Scheme4 Sell");

   ArrayInitialize(BuyScheme1, EMPTY_VALUE);
   ArrayInitialize(SellScheme1, EMPTY_VALUE);
   ArrayInitialize(BuyScheme2, EMPTY_VALUE);
   ArrayInitialize(SellScheme2, EMPTY_VALUE);
   ArrayInitialize(BuyScheme3, EMPTY_VALUE);
   ArrayInitialize(SellScheme3, EMPTY_VALUE);
   ArrayInitialize(BuyScheme4, EMPTY_VALUE);
   ArrayInitialize(SellScheme4, EMPTY_VALUE);

   g_pointValue = Point;
   if(Digits == 3 || Digits == 5)
      g_pointValue = Point * 10.0;

   if(InpApplyChartTheme)
   {
      ChartSetInteger(0, CHART_SHOW_GRID, false);
      ChartSetInteger(0, CHART_COLOR_BACKGROUND, InpChartBackground);
      ChartSetInteger(0, CHART_COLOR_FOREGROUND, InpChartForeground);
      ChartSetInteger(0, CHART_COLOR_GRID, InpChartBackground);
      ChartSetInteger(0, CHART_COLOR_CANDLE_BULL, InpBullCandleColor);
      ChartSetInteger(0, CHART_COLOR_CANDLE_BEAR, InpBearCandleColor);
      ChartSetInteger(0, CHART_COLOR_CHART_UP, InpBullCandleColor);
      ChartSetInteger(0, CHART_COLOR_CHART_DOWN, InpBearCandleColor);
   }

   return(INIT_SUCCEEDED);
}

void OnDeinit(const int reason)
{
   int total = ObjectsTotal();
   for(int i = total - 1; i >= 0; i--)
   {
      string name = ObjectName(i);
      if(StringFind(name, g_objectPrefix) == 0)
         ObjectDelete(name);
   }
}

double PriceTolerance()
{
   return(InpZoneTolerancePoints * g_pointValue);
}

double DisplacementValue()
{
   return(InpMinDisplacementPoints * g_pointValue);
}

bool IsSwingHigh(const int shift)
{
   if(shift < InpSwingStrength || shift >= Bars - InpSwingStrength)
      return(false);

   for(int i = 1; i <= InpSwingStrength; i++)
   {
      if(High[shift] <= High[shift - i] || High[shift] < High[shift + i])
         return(false);
   }
   return(true);
}

bool IsSwingLow(const int shift)
{
   if(shift < InpSwingStrength || shift >= Bars - InpSwingStrength)
      return(false);

   for(int i = 1; i <= InpSwingStrength; i++)
   {
      if(Low[shift] >= Low[shift - i] || Low[shift] > Low[shift + i])
         return(false);
   }
   return(true);
}

int FindPreviousSwingHigh(const int startShift, const int maxDepth)
{
   int endShift = MathMin(Bars - InpSwingStrength - 1, startShift + maxDepth);
   for(int s = startShift + 1; s <= endShift; s++)
   {
      if(IsSwingHigh(s))
         return(s);
   }
   return(-1);
}

int FindPreviousSwingLow(const int startShift, const int maxDepth)
{
   int endShift = MathMin(Bars - InpSwingStrength - 1, startShift + maxDepth);
   for(int s = startShift + 1; s <= endShift; s++)
   {
      if(IsSwingLow(s))
         return(s);
   }
   return(-1);
}

string MakeObjectName(const string role, const int shift, const int scheme)
{
   return(g_objectPrefix + role + "_" + IntegerToString(scheme) + "_" + IntegerToString(shift));
}

datetime FutureTime(const int shift, const int barsForward)
{
   int target = shift - barsForward;
   if(target < 0)
      target = 0;
   return(Time[target]);
}

datetime PastTime(const int shift, const int barsBack)
{
   int target = shift + barsBack;
   if(target > Bars - 1)
      target = Bars - 1;
   return(Time[target]);
}

double EntryAnchorPrice(const int shift, const int direction)
{
   double padding = 8.0 * g_pointValue;
   if(direction > 0)
      return(Low[shift] - padding);
   return(High[shift] + padding);
}

color StructureColor(const int direction)
{
   if(direction > 0)
      return(InpBullStructureColor);
   return(InpBearStructureColor);
}

void DrawHorizontalLevel(const string name,
                         const datetime time1,
                         const datetime time2,
                         const double price,
                         const color clr,
                         const ENUM_LINE_STYLE style,
                         const int width)
{
   if(ObjectFind(0, name) == -1)
      ObjectCreate(0, name, OBJ_TREND, 0, time1, price, time2, price);

   ObjectSetInteger(0, name, OBJPROP_RAY_RIGHT, false);
   ObjectSetInteger(0, name, OBJPROP_RAY_LEFT, false);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectMove(0, name, 0, time1, price);
   ObjectMove(0, name, 1, time2, price);
}

void DrawTextLabel(const string name,
                   const datetime when,
                   const double price,
                   const string text,
                   const color clr,
                   const int fontSize)
{
   if(ObjectFind(0, name) == -1)
      ObjectCreate(0, name, OBJ_TEXT, 0, when, price);

   ObjectSetString(0, name, OBJPROP_TEXT, text);
   ObjectSetString(0, name, OBJPROP_FONT, "Arial");
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE, fontSize);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectMove(0, name, 0, when, price);
}

void DrawMarker(const string name,
                const datetime when,
                const double price,
                const color clr,
                const int arrowCode,
                const int width)
{
   if(ObjectFind(0, name) == -1)
      ObjectCreate(0, name, OBJ_ARROW, 0, when, price);

   ObjectSetInteger(0, name, OBJPROP_ARROWCODE, arrowCode);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, width);
   ObjectMove(0, name, 0, when, price);
}

void DrawStructureCircle(const string name,
                         const datetime when,
                         const double price,
                         const color outerColor,
                         const color innerColor)
{
   if(!InpShowStructureCircles)
      return;

   DrawMarker(name + "_outer", when, price, outerColor, 108, InpStructureCircleOuterSize);
   DrawMarker(name + "_inner", when, price, innerColor, 108, InpStructureCircleInnerSize);
}

void DrawZone(const string name,
              const datetime time1,
              const datetime time2,
              const double price1,
              const double price2,
              const color clr,
              const ENUM_LINE_STYLE style,
              const bool back)
{
   if(ObjectFind(0, name) == -1)
      ObjectCreate(0, name, OBJ_RECTANGLE, 0, time1, price1, time2, price2);

   ObjectSetInteger(0, name, OBJPROP_BACK, back);
   ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
   ObjectSetInteger(0, name, OBJPROP_STYLE, style);
   ObjectSetInteger(0, name, OBJPROP_WIDTH, InpZoneBorderWidth);
   ObjectSetInteger(0, name, OBJPROP_FILL, true);
   ObjectMove(0, name, 0, time1, price1);
   ObjectMove(0, name, 1, time2, price2);
}

void GetShiftRangeBounds(const int newerShift,
                         const int olderShift,
                         double &rangeLow,
                         double &rangeHigh)
{
   int startShift = MathMax(0, newerShift);
   int endShift = MathMin(Bars - 1, olderShift);
   rangeLow = Low[startShift];
   rangeHigh = High[startShift];

   for(int s = startShift + 1; s <= endShift; s++)
   {
      if(Low[s] < rangeLow)
         rangeLow = Low[s];
      if(High[s] > rangeHigh)
         rangeHigh = High[s];
   }
}

string SchemePatternShort(const int scheme, const bool usesIFC)
{
   if(scheme == 1)
      return("S1 ChoCh+IDM+OB");
   if(scheme == 2)
      return("S2 ChoCh+IFC Retest");
   if(scheme == 3)
      return(usesIFC ? "S3 ChoCh+BoS+IFC" : "S3 ChoCh+BoS+OB");
   if(scheme == 4)
      return("S4 POI+IFC Sweep");
   if(scheme == 5)
      return("S5 SMT Filter");
   return("Entry Model");
}

string SchemePatternDetail(const int scheme, const int direction, const bool usesIFC)
{
   string side = (direction > 0 ? "Buy" : "Sell");

   if(scheme == 1)
      return(side + " from first IDM sweep into order block");
   if(scheme == 2)
      return(side + " on IFC retest after IDM liquidity grab");
   if(scheme == 3)
      return(side + (usesIFC ? " continuation after BoS using IFC retest" : " continuation after BoS using order block"));
   if(scheme == 4)
      return(side + " directly on IFC liquidity sweep inside POI");
   if(scheme == 5)
      return(side + " from POI block after liquidity, SMT block ignored");
   return(side + " entry");
}

void DrawEntryPatternFrame(const int shift,
                           const int direction,
                           const int scheme,
                           const bool usesIFC)
{
   if(!InpShowEntryPatternFrame)
      return;

   int newerShift = MathMax(0, shift - 1);
   int olderShift = MathMin(Bars - 1, shift + 2);
   double frameLow = 0.0;
   double frameHigh = 0.0;
   GetShiftRangeBounds(newerShift, olderShift, frameLow, frameHigh);

   double padding = 10.0 * g_pointValue;
   string frameName = MakeObjectName("PatternFrame", shift, scheme);
   color frameColor = StructureColor(direction);

   DrawZone(frameName,
            Time[olderShift],
            Time[newerShift],
            frameHigh + padding,
            frameLow - padding,
            InpPatternFrameColor,
            STYLE_DASH,
            false);

   DrawTextLabel(frameName + "_title",
                 Time[shift],
                 (direction > 0 ? frameLow - (padding * 2.0) : frameHigh + (padding * 2.0)),
                 SchemePatternShort(scheme, usesIFC),
                 frameColor,
                 InpStructureTextSize);

   if(!InpOnlyCoreVideoElements)
   {
      DrawTextLabel(frameName + "_detail",
                    Time[shift],
                    (direction > 0 ? frameLow - (padding * 3.5) : frameHigh + (padding * 3.5)),
                    SchemePatternDetail(scheme, direction, usesIFC),
                    frameColor,
                    InpStructureTextSize);
   }
}

void DrawSecondaryBlockHint(const int shift,
                            const int scheme,
                            const int blockShift,
                            const double zoneLow,
                            const double zoneHigh,
                            const string text)
{
   if(blockShift < 0)
      return;

   DrawZone(MakeObjectName("SecondaryBlock", shift, scheme),
            PastTime(blockShift, 1),
            FutureTime(shift, 1),
            zoneHigh,
            zoneLow,
            InpConflictColor,
            STYLE_DOT,
            true);

   DrawTextLabel(MakeObjectName("SecondaryBlockText", shift, scheme),
                 Time[blockShift],
                 zoneHigh,
                 text,
                 InpConflictColor,
                 InpStructureTextSize);
}

bool FindNearestFVG(const int signalShift,
                    const int olderLimitShift,
                    const int direction,
                    int &fvgShift,
                    double &fvgLow,
                    double &fvgHigh)
{
   fvgShift = -1;
   fvgLow = 0.0;
   fvgHigh = 0.0;

   int endShift = MathMin(Bars - 3, olderLimitShift);
   double minGap = 3.0 * g_pointValue;

   for(int s = signalShift + 1; s <= endShift; s++)
   {
      if(direction > 0)
      {
         if(Low[s - 1] > High[s + 1] + minGap)
         {
            fvgShift = s;
            fvgLow = High[s + 1];
            fvgHigh = Low[s - 1];
            return(true);
         }
      }
      else
      {
         if(High[s - 1] < Low[s + 1] - minGap)
         {
            fvgShift = s;
            fvgLow = High[s - 1];
            fvgHigh = Low[s + 1];
            return(true);
         }
      }
   }

   return(false);
}

int FindNearestLiquidityPoint(const int signalShift,
                              const int olderLimitShift,
                              const int direction)
{
   int endShift = MathMin(Bars - InpSwingStrength - 1, olderLimitShift);

   for(int s = signalShift + 1; s <= endShift; s++)
   {
      if(direction > 0 && IsSwingLow(s))
         return(s);
      if(direction < 0 && IsSwingHigh(s))
         return(s);
   }

   return(-1);
}

bool IsBullishOrderBlock(const int shift)
{
   if(shift < 1 || shift >= Bars - 2)
      return(false);

   if(Close[shift] >= Open[shift])
      return(false);

   if(Close[shift - 1] <= High[shift] + DisplacementValue())
      return(false);

   return(true);
}

bool IsBearishOrderBlock(const int shift)
{
   if(shift < 1 || shift >= Bars - 2)
      return(false);

   if(Close[shift] <= Open[shift])
      return(false);

   if(Close[shift - 1] >= Low[shift] - DisplacementValue())
      return(false);

   return(true);
}

void GetBullishBlockZone(const int shift, double &zoneLow, double &zoneHigh)
{
   zoneLow = Low[shift];
   zoneHigh = (InpUseWickForBlocks ? High[shift] : Open[shift]);

   if(!InpUseWickForBlocks)
      zoneHigh = MathMax(Open[shift], Close[shift]);
}

void GetBearishBlockZone(const int shift, double &zoneLow, double &zoneHigh)
{
   zoneHigh = High[shift];
   zoneLow = (InpUseWickForBlocks ? Low[shift] : Open[shift]);

   if(!InpUseWickForBlocks)
      zoneLow = MathMin(Open[shift], Close[shift]);
}

bool CandleTouchesZone(const int shift, const double zoneLow, const double zoneHigh)
{
   double tol = PriceTolerance();
   if(High[shift] < zoneLow - tol)
      return(false);
   if(Low[shift] > zoneHigh + tol)
      return(false);
   return(true);
}

bool DetectBullishHTFZoneAt(const int hShift, double &zoneLow, double &zoneHigh)
{
   if(hShift < 1)
      return(false);

   double open0 = iOpen(NULL, InpHigherTF, hShift);
   double close0 = iClose(NULL, InpHigherTF, hShift);
   double high0 = iHigh(NULL, InpHigherTF, hShift);
   double low0 = iLow(NULL, InpHigherTF, hShift);
   double close1 = iClose(NULL, InpHigherTF, hShift - 1);

   if(close0 >= open0)
      return(false);

   if(close1 <= high0 + DisplacementValue())
      return(false);

   zoneLow = low0;
   zoneHigh = MathMax(open0, close0);
   return(true);
}

bool DetectBearishHTFZoneAt(const int hShift, double &zoneLow, double &zoneHigh)
{
   if(hShift < 1)
      return(false);

   double open0 = iOpen(NULL, InpHigherTF, hShift);
   double close0 = iClose(NULL, InpHigherTF, hShift);
   double low0 = iLow(NULL, InpHigherTF, hShift);
   double high0 = iHigh(NULL, InpHigherTF, hShift);
   double close1 = iClose(NULL, InpHigherTF, hShift - 1);

   if(close0 <= open0)
      return(false);

   if(close1 >= low0 - DisplacementValue())
      return(false);

   zoneLow = MathMin(open0, close0);
   zoneHigh = high0;
   return(true);
}

int GetActivePOIDirection(const int shift, double &zoneLow, double &zoneHigh)
{
   int hShift = iBarShift(NULL, InpHigherTF, Time[shift], false);
   if(hShift < 1)
      return(0);

   double tol = PriceTolerance();
   double priceLow = Low[shift];
   double priceHigh = High[shift];
   int hBars = iBars(NULL, InpHigherTF);
   int endShift = MathMin(hBars - 2, hShift + InpHTFLookback);

   for(int s = hShift + 1; s <= endShift; s++)
   {
      double zl = 0.0;
      double zh = 0.0;

      if(DetectBullishHTFZoneAt(s, zl, zh))
      {
         if(priceHigh >= zl - tol && priceLow <= zh + tol)
         {
            zoneLow = zl;
            zoneHigh = zh;
            return(1);
         }
      }

      if(DetectBearishHTFZoneAt(s, zl, zh))
      {
         if(priceHigh >= zl - tol && priceLow <= zh + tol)
         {
            zoneLow = zl;
            zoneHigh = zh;
            return(-1);
         }
      }
   }

   return(0);
}

bool FindRecentChoCh(const int signalShift, const int direction, StructureBreak &chochInfo)
{
   int endShift = MathMin(Bars - InpSwingStrength - 1, signalShift + InpSignalLookback);
   double tol = PriceTolerance();

   for(int s = signalShift + 2; s <= endShift; s++)
   {
      if(direction > 0)
      {
         int prevHigh = FindPreviousSwingHigh(s, InpSignalLookback);
         if(prevHigh > 0 && Close[s] > High[prevHigh] + tol)
         {
            chochInfo.shift = s;
            chochInfo.level = High[prevHigh];
            return(true);
         }
      }
      else
      {
         int prevLow = FindPreviousSwingLow(s, InpSignalLookback);
         if(prevLow > 0 && Close[s] < Low[prevLow] - tol)
         {
            chochInfo.shift = s;
            chochInfo.level = Low[prevLow];
            return(true);
         }
      }
   }
   return(false);
}

int FindFirstPullbackAfterChoCh(const int signalShift, const int chochShift, const int direction)
{
   for(int s = chochShift - 1; s > signalShift; s--)
   {
      if(direction > 0 && IsSwingLow(s))
         return(s);
      if(direction < 0 && IsSwingHigh(s))
         return(s);
   }
   return(-1);
}

bool FindNearestOrderBlock(const int signalShift,
                           const int olderLimitShift,
                           const int direction,
                           double &zoneLow,
                           double &zoneHigh,
                           int &blockShift)
{
   int endShift = MathMin(Bars - 2, olderLimitShift);
   for(int s = signalShift + 1; s <= endShift; s++)
   {
      if(direction > 0 && IsBullishOrderBlock(s))
      {
         GetBullishBlockZone(s, zoneLow, zoneHigh);
         blockShift = s;
         return(true);
      }
      if(direction < 0 && IsBearishOrderBlock(s))
      {
         GetBearishBlockZone(s, zoneLow, zoneHigh);
         blockShift = s;
         return(true);
      }
   }
   return(false);
}

bool FindOldestOrderBlock(const int signalShift,
                          const int olderLimitShift,
                          const int direction,
                          double &zoneLow,
                          double &zoneHigh,
                          int &blockShift)
{
   int endShift = MathMin(Bars - 2, olderLimitShift);

   for(int s = endShift; s >= signalShift + 1; s--)
   {
      if(direction > 0 && IsBullishOrderBlock(s))
      {
         GetBullishBlockZone(s, zoneLow, zoneHigh);
         blockShift = s;
         return(true);
      }
      if(direction < 0 && IsBearishOrderBlock(s))
      {
         GetBearishBlockZone(s, zoneLow, zoneHigh);
         blockShift = s;
         return(true);
      }
   }

   return(false);
}

bool FindNewestOrderBlockBetween(const int signalShift,
                                 const int olderBlockShift,
                                 const int direction,
                                 double &zoneLow,
                                 double &zoneHigh,
                                 int &blockShift)
{
   if(olderBlockShift <= signalShift + 1)
      return(false);

   for(int s = signalShift + 1; s < olderBlockShift; s++)
   {
      if(direction > 0 && IsBullishOrderBlock(s))
      {
         GetBullishBlockZone(s, zoneLow, zoneHigh);
         blockShift = s;
         return(true);
      }
      if(direction < 0 && IsBearishOrderBlock(s))
      {
         GetBearishBlockZone(s, zoneLow, zoneHigh);
         blockShift = s;
         return(true);
      }
   }

   return(false);
}

bool IsBullishSweepFromIDM(const int shift, const int idmShift)
{
   double tol = PriceTolerance();
   return(Low[shift] < Low[idmShift] - tol && Close[shift] > Low[idmShift]);
}

bool IsBearishSweepFromIDM(const int shift, const int idmShift)
{
   double tol = PriceTolerance();
   return(High[shift] > High[idmShift] + tol && Close[shift] < High[idmShift]);
}

bool IsBullishIFC(const int shift, const int idmShift)
{
   double range = High[shift] - Low[shift];
   if(range <= 0.0)
      return(false);

   if(!IsBullishSweepFromIDM(shift, idmShift))
      return(false);

   if(Close[shift] <= Open[shift])
      return(false);

   double closeLocation = (Close[shift] - Low[shift]) / range;
   return(closeLocation >= InpIFCBodyRatio);
}

bool IsBearishIFC(const int shift, const int idmShift)
{
   double range = High[shift] - Low[shift];
   if(range <= 0.0)
      return(false);

   if(!IsBearishSweepFromIDM(shift, idmShift))
      return(false);

   if(Close[shift] >= Open[shift])
      return(false);

   double closeLocation = (High[shift] - Close[shift]) / range;
   return(closeLocation >= InpIFCBodyRatio);
}

bool IsBullishIFCFromLiquidity(const int shift, const int liquidityShift)
{
   double range = High[shift] - Low[shift];
   if(range <= 0.0)
      return(false);

   if(Low[shift] >= Low[liquidityShift] - PriceTolerance())
      return(false);

   if(Close[shift] <= Open[shift])
      return(false);

   double closeLocation = (Close[shift] - Low[shift]) / range;
   return(closeLocation >= InpIFCBodyRatio);
}

bool IsBearishIFCFromLiquidity(const int shift, const int liquidityShift)
{
   double range = High[shift] - Low[shift];
   if(range <= 0.0)
      return(false);

   if(High[shift] <= High[liquidityShift] + PriceTolerance())
      return(false);

   if(Close[shift] >= Open[shift])
      return(false);

   double closeLocation = (High[shift] - Close[shift]) / range;
   return(closeLocation >= InpIFCBodyRatio);
}

void GetIFCZone(const int shift, const int direction, double &zoneLow, double &zoneHigh)
{
   if(direction > 0)
   {
      zoneLow = Low[shift];
      zoneHigh = MathMax(Open[shift], Close[shift]);
   }
   else
   {
      zoneLow = MathMin(Open[shift], Close[shift]);
      zoneHigh = High[shift];
   }
}

bool IsFirstRetest(const int signalShift,
                   const int ifcShift,
                   const double zoneLow,
                   const double zoneHigh)
{
   if(!CandleTouchesZone(signalShift, zoneLow, zoneHigh))
      return(false);

   for(int s = signalShift + 1; s < ifcShift; s++)
   {
      if(CandleTouchesZone(s, zoneLow, zoneHigh))
         return(false);
   }
   return(true);
}

bool FindRecentBOS(const int signalShift, const int chochShift, const int direction, StructureBreak &bosInfo)
{
   double tol = PriceTolerance();

   for(int s = chochShift - 1; s > signalShift; s--)
   {
      if(direction > 0)
      {
         int prevHigh = FindPreviousSwingHigh(s, InpSignalLookback);
         if(prevHigh > 0 && Close[s] > High[prevHigh] + tol)
         {
            bosInfo.shift = s;
            bosInfo.level = High[prevHigh];
            return(true);
         }
      }
      else
      {
         int prevLow = FindPreviousSwingLow(s, InpSignalLookback);
         if(prevLow > 0 && Close[s] < Low[prevLow] - tol)
         {
            bosInfo.shift = s;
            bosInfo.level = Low[prevLow];
            return(true);
         }
      }
   }
   return(false);
}

int FindFirstPullbackAfterBOS(const int signalShift, const int bosShift, const int direction)
{
   for(int s = bosShift - 1; s > signalShift; s--)
   {
      if(direction > 0 && IsSwingLow(s))
         return(s);
      if(direction < 0 && IsSwingHigh(s))
         return(s);
   }
   return(-1);
}

bool DetectScheme1(const int shift,
                   const int direction,
                   StructureBreak &chochInfo,
                   int &idmShift,
                   int &blockShift,
                   double &blockLow,
                   double &blockHigh)
{
   chochInfo.shift = -1;
   chochInfo.level = 0.0;
   idmShift = -1;
   blockShift = -1;
   blockLow = 0.0;
   blockHigh = 0.0;

   if(!FindRecentChoCh(shift, direction, chochInfo))
      return(false);

   idmShift = FindFirstPullbackAfterChoCh(shift, chochInfo.shift, direction);
   if(idmShift < 0)
      return(false);

   if(!FindNearestOrderBlock(shift, idmShift + InpRetestWindow, direction, blockLow, blockHigh, blockShift))
      return(false);

   if(direction > 0)
   {
      if(!IsBullishSweepFromIDM(shift, idmShift))
         return(false);
   }
   else
   {
      if(!IsBearishSweepFromIDM(shift, idmShift))
         return(false);
   }

   return(CandleTouchesZone(shift, blockLow, blockHigh));
}

bool DetectScheme2(const int shift,
                   const int direction,
                   StructureBreak &chochInfo,
                   int &idmShift,
                   int &ifcShift,
                   double &zoneLow,
                   double &zoneHigh)
{
   chochInfo.shift = -1;
   chochInfo.level = 0.0;
   idmShift = -1;
   ifcShift = -1;
   zoneLow = 0.0;
   zoneHigh = 0.0;

   if(!FindRecentChoCh(shift, direction, chochInfo))
      return(false);

   idmShift = FindFirstPullbackAfterChoCh(shift, chochInfo.shift, direction);
   if(idmShift < 0)
      return(false);

   int searchEnd = MathMin(Bars - 2, idmShift + InpRetestWindow);
   for(int currentIFCShift = shift + 1; currentIFCShift <= searchEnd; currentIFCShift++)
   {
      bool validIFC = (direction > 0 ? IsBullishIFC(currentIFCShift, idmShift) : IsBearishIFC(currentIFCShift, idmShift));
      if(!validIFC)
         continue;

      GetIFCZone(currentIFCShift, direction, zoneLow, zoneHigh);

      if(IsFirstRetest(shift, currentIFCShift, zoneLow, zoneHigh))
      {
         ifcShift = currentIFCShift;
         return(true);
      }
   }

   return(false);
}

bool DetectScheme3(const int shift,
                   const int direction,
                   StructureBreak &chochInfo,
                   StructureBreak &bosInfo,
                   int &idmShift,
                   int &blockShift,
                   int &ifcShift,
                   double &zoneLow,
                   double &zoneHigh)
{
   chochInfo.shift = -1;
   chochInfo.level = 0.0;
   bosInfo.shift = -1;
   bosInfo.level = 0.0;
   idmShift = -1;
   blockShift = -1;
   ifcShift = -1;
   zoneLow = 0.0;
   zoneHigh = 0.0;

   if(!FindRecentChoCh(shift, direction, chochInfo))
      return(false);

   if(!FindRecentBOS(shift, chochInfo.shift, direction, bosInfo))
      return(false);

   idmShift = FindFirstPullbackAfterBOS(shift, bosInfo.shift, direction);
   if(idmShift < 0)
      return(false);

   bool hasBlock = FindNearestOrderBlock(shift, idmShift + InpRetestWindow, direction, zoneLow, zoneHigh, blockShift);

   if(direction > 0)
   {
      if(!IsBullishSweepFromIDM(shift, idmShift))
         return(false);
   }
   else
   {
      if(!IsBearishSweepFromIDM(shift, idmShift))
         return(false);
   }

   if(hasBlock && CandleTouchesZone(shift, zoneLow, zoneHigh))
      return(true);

   int searchEnd = MathMin(Bars - 2, idmShift + InpRetestWindow);
   for(int currentIFCShift = shift + 1; currentIFCShift <= searchEnd; currentIFCShift++)
   {
      bool validIFC = (direction > 0 ? IsBullishIFC(currentIFCShift, idmShift) : IsBearishIFC(currentIFCShift, idmShift));
      if(!validIFC)
         continue;

      GetIFCZone(currentIFCShift, direction, zoneLow, zoneHigh);
      if(IsFirstRetest(shift, currentIFCShift, zoneLow, zoneHigh))
      {
         ifcShift = currentIFCShift;
         return(true);
      }
   }

   return(false);
}

bool DetectScheme4(const int shift,
                   const int direction,
                   StructureBreak &chochInfo,
                   int &liquidityShift,
                   int &blockShift,
                   double &zoneLow,
                   double &zoneHigh)
{
   chochInfo.shift = -1;
   chochInfo.level = 0.0;
   liquidityShift = -1;
   blockShift = -1;
   zoneLow = 0.0;
   zoneHigh = 0.0;

   if(!FindRecentChoCh(shift, direction, chochInfo))
      return(false);

   liquidityShift = FindNearestLiquidityPoint(shift, chochInfo.shift + InpRetestWindow, direction);
   if(liquidityShift < 0)
      return(false);

   if(!FindNearestOrderBlock(shift, chochInfo.shift + InpRetestWindow, direction, zoneLow, zoneHigh, blockShift))
      return(false);

   bool isIFC = (direction > 0 ? IsBullishIFCFromLiquidity(shift, liquidityShift) : IsBearishIFCFromLiquidity(shift, liquidityShift));
   if(!isIFC)
      return(false);

   return(CandleTouchesZone(shift, zoneLow, zoneHigh));
}

bool DetectScheme5(const int shift,
                   const int direction,
                   StructureBreak &chochInfo,
                   int &idmShift,
                   int &originBlockShift,
                   int &smtBlockShift,
                   double &originLow,
                   double &originHigh,
                   double &smtLow,
                   double &smtHigh)
{
   chochInfo.shift = -1;
   chochInfo.level = 0.0;
   idmShift = -1;
   originBlockShift = -1;
   smtBlockShift = -1;
   originLow = 0.0;
   originHigh = 0.0;
   smtLow = 0.0;
   smtHigh = 0.0;

   if(!FindRecentChoCh(shift, direction, chochInfo))
      return(false);

   idmShift = FindFirstPullbackAfterChoCh(shift, chochInfo.shift, direction);
   if(idmShift < 0)
      return(false);

   if(!FindOldestOrderBlock(shift, chochInfo.shift + InpRetestWindow, direction, originLow, originHigh, originBlockShift))
      return(false);

   if(!FindNewestOrderBlockBetween(shift, originBlockShift, direction, smtLow, smtHigh, smtBlockShift))
      return(false);

   if(direction > 0)
   {
      if(!IsBullishSweepFromIDM(shift, idmShift))
         return(false);
   }
   else
   {
      if(!IsBearishSweepFromIDM(shift, idmShift))
         return(false);
   }

   if(!CandleTouchesZone(shift, originLow, originHigh))
      return(false);

   if(CandleTouchesZone(shift, smtLow, smtHigh))
      return(false);

   return(true);
}

void ClearBuffersAt(const int shift)
{
   BuyScheme1[shift] = EMPTY_VALUE;
   SellScheme1[shift] = EMPTY_VALUE;
   BuyScheme2[shift] = EMPTY_VALUE;
   SellScheme2[shift] = EMPTY_VALUE;
   BuyScheme3[shift] = EMPTY_VALUE;
   SellScheme3[shift] = EMPTY_VALUE;
   BuyScheme4[shift] = EMPTY_VALUE;
   SellScheme4[shift] = EMPTY_VALUE;
}

void PlotSignal(const int shift, const int direction, const int scheme)
{
   if(!InpShowSignalArrows)
      return;

   double padding = 8.0 * g_pointValue;

   if(scheme == 1)
   {
      if(direction > 0)
         BuyScheme1[shift] = Low[shift] - padding;
      else
         SellScheme1[shift] = High[shift] + padding;
   }
   else if(scheme == 2)
   {
      if(direction > 0)
         BuyScheme2[shift] = Low[shift] - padding;
      else
         SellScheme2[shift] = High[shift] + padding;
   }
   else if(scheme == 3)
   {
      if(direction > 0)
         BuyScheme3[shift] = Low[shift] - padding;
      else
         SellScheme3[shift] = High[shift] + padding;
   }
   else if(scheme == 4)
   {
      if(direction > 0)
         BuyScheme4[shift] = Low[shift] - padding;
      else
         SellScheme4[shift] = High[shift] + padding;
   }
   else if(scheme == 5)
   {
      return;
   }
}

void DrawSignalDecorations(const int shift,
                           const int direction,
                           const int scheme,
                           const double poiLow,
                           const double poiHigh,
                           const StructureBreak &chochInfo,
                           const StructureBreak &bosInfo,
                           const int idmShift,
                           const int zoneShift,
                           const double zoneLow,
                           const double zoneHigh,
                           const ZoneInfo &fvgInfo,
                           const string pivotLabel)
{
   color baseColor = StructureColor(direction);
   double labelOffset = 18.0 * g_pointValue;

   if(InpShowPOIZone && !InpOnlyCoreVideoElements)
   {
      DrawZone(MakeObjectName("POI", shift, scheme),
               PastTime(shift, 20),
               FutureTime(shift, 8),
               poiHigh,
               poiLow,
               InpPOIColor,
               STYLE_SOLID,
               true);
   }

   if(InpShowOrderBlockZone && zoneShift >= 0)
   {
      bool usesIFCZone = (scheme == 2 || scheme == 4 || (scheme == 3 && zoneShift != idmShift && zoneShift >= 0));
      color zoneColor = (usesIFCZone ? InpIFCColor : InpBlockColor);
      DrawZone(MakeObjectName("Zone", shift, scheme),
               PastTime(zoneShift, 2),
               FutureTime(shift, 5),
               zoneHigh,
               zoneLow,
               zoneColor,
               STYLE_SOLID,
               true);
   }

   if(InpShowFVGZone && fvgInfo.exists)
   {
      DrawZone(MakeObjectName("FVG", shift, scheme),
               PastTime(fvgInfo.shift, 1),
               FutureTime(shift, 4),
               fvgInfo.high,
               fvgInfo.low,
               InpFVGColor,
               STYLE_SOLID,
               true);
      if(!InpOnlyCoreVideoElements)
      {
         DrawTextLabel(MakeObjectName("FVGText", shift, scheme),
                       Time[fvgInfo.shift],
                       fvgInfo.high,
                       "FVG",
                       InpFVGColor,
                       InpStructureTextSize);
      }
   }

   if(InpShowChoCh && chochInfo.shift >= 0)
   {
      DrawHorizontalLevel(MakeObjectName("ChoChLine", shift, scheme),
                          Time[chochInfo.shift],
                          FutureTime(shift, 3),
                          chochInfo.level,
                          baseColor,
                          STYLE_DASH,
                          InpStructureLineWidth);
      DrawStructureCircle(MakeObjectName("ChoChPoint", shift, scheme),
                          Time[chochInfo.shift],
                          chochInfo.level,
                          baseColor,
                          InpChartBackground);
      DrawTextLabel(MakeObjectName("ChoChText", shift, scheme),
                    Time[chochInfo.shift],
                    chochInfo.level + (direction > 0 ? labelOffset : -labelOffset),
                    "ChoCh",
                    baseColor,
                    InpStructureTextSize);
   }

   if(InpShowIDM && idmShift >= 0)
   {
      double idmPrice = (direction > 0 ? Low[idmShift] : High[idmShift]);
      DrawHorizontalLevel(MakeObjectName("IDMLine", shift, scheme),
                          Time[idmShift],
                          FutureTime(shift, 2),
                          idmPrice,
                          InpSweepColor,
                          STYLE_DOT,
                          InpStructureLineWidth);
      DrawStructureCircle(MakeObjectName("IDMPoint", shift, scheme),
                          Time[idmShift],
                          idmPrice,
                          InpConflictColor,
                          InpChartBackground);
      DrawTextLabel(MakeObjectName("IDMText", shift, scheme),
                    Time[idmShift],
                    idmPrice + (direction > 0 ? labelOffset : -labelOffset),
                    pivotLabel,
                    InpSweepColor,
                    InpStructureTextSize);
   }

   if(InpShowBoS && bosInfo.shift >= 0)
   {
      DrawHorizontalLevel(MakeObjectName("BOSLine", shift, scheme),
                          Time[bosInfo.shift],
                          FutureTime(shift, 2),
                          bosInfo.level,
                          baseColor,
                          STYLE_SOLID,
                          InpStructureLineWidth);
      DrawStructureCircle(MakeObjectName("BOSPoint", shift, scheme),
                          Time[bosInfo.shift],
                          bosInfo.level,
                          baseColor,
                          InpChartBackground);
      DrawTextLabel(MakeObjectName("BOSText", shift, scheme),
                    Time[bosInfo.shift],
                    bosInfo.level + (direction > 0 ? labelOffset : -labelOffset),
                    "BoS",
                    baseColor,
                    InpStructureTextSize);
   }

   if(InpShowSignalArrows)
   {
      DrawMarker(MakeObjectName("EntryPoint", shift, scheme),
                 Time[shift],
                 EntryAnchorPrice(shift, direction),
                 baseColor,
                 (direction > 0 ? 241 : 242),
                 2);
   }

   if(InpShowEntryLabels && !InpOnlyCoreVideoElements)
   {
      DrawTextLabel(MakeObjectName("EntryText", shift, scheme),
                    Time[shift],
                    EntryAnchorPrice(shift, direction) + (direction > 0 ? -labelOffset : labelOffset),
                    "S" + IntegerToString(scheme) + (direction > 0 ? " Buy" : " Sell"),
                    baseColor,
                    InpStructureTextSize);
   }

   DrawEntryPatternFrame(shift, direction, scheme, (scheme == 2 || (scheme == 3 && zoneShift != idmShift && zoneShift >= 0)));
}

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   if(rates_total < 200)
      return(0);

   int total = ObjectsTotal();
   for(int i = total - 1; i >= 0; i--)
   {
      string name = ObjectName(i);
      if(StringFind(name, g_objectPrefix) == 0)
         ObjectDelete(name);
   }

   ArrayInitialize(BuyScheme1, EMPTY_VALUE);
   ArrayInitialize(SellScheme1, EMPTY_VALUE);
   ArrayInitialize(BuyScheme2, EMPTY_VALUE);
   ArrayInitialize(SellScheme2, EMPTY_VALUE);
   ArrayInitialize(BuyScheme3, EMPTY_VALUE);
   ArrayInitialize(SellScheme3, EMPTY_VALUE);
   ArrayInitialize(BuyScheme4, EMPTY_VALUE);
   ArrayInitialize(SellScheme4, EMPTY_VALUE);

   int calculationWindow = InpVisualLookbackBars + InpSignalLookback + InpHTFLookback + InpRetestWindow + 80;
   int start = MathMin(rates_total - 1, MathMax(250, calculationWindow));

   for(int shift = start; shift >= 0; shift--)
   {
      ClearBuffersAt(shift);

      double poiLow = 0.0;
      double poiHigh = 0.0;
      int direction = GetActivePOIDirection(shift, poiLow, poiHigh);
      if(direction == 0)
         continue;

      StructureBreak chochInfo;
      StructureBreak bosInfo;
      ZoneInfo fvgInfo;
      fvgInfo.shift = -1;
      fvgInfo.low = 0.0;
      fvgInfo.high = 0.0;
      fvgInfo.exists = false;
      int idmShift = -1;
      int zoneShift = -1;
      double zoneLow = 0.0;
      double zoneHigh = 0.0;
      int smtBlockShift = -1;
      double smtLow = 0.0;
      double smtHigh = 0.0;

      if(InpShowScheme1 && DetectScheme1(shift, direction, chochInfo, idmShift, zoneShift, zoneLow, zoneHigh))
      {
         PlotSignal(shift, direction, 1);
         if(shift <= InpVisualLookbackBars)
         {
            StructureBreak noBos;
            noBos.shift = -1;
            noBos.level = 0.0;
            fvgInfo.exists = FindNearestFVG(shift, idmShift + InpRetestWindow, direction, fvgInfo.shift, fvgInfo.low, fvgInfo.high);
            DrawSignalDecorations(shift, direction, 1, poiLow, poiHigh, chochInfo, noBos, idmShift, zoneShift, zoneLow, zoneHigh, fvgInfo, "IDM");
         }
      }

      if(InpShowScheme2 && DetectScheme2(shift, direction, chochInfo, idmShift, zoneShift, zoneLow, zoneHigh))
      {
         PlotSignal(shift, direction, 2);
         if(shift <= InpVisualLookbackBars)
         {
            StructureBreak noBos;
            noBos.shift = -1;
            noBos.level = 0.0;
            fvgInfo.exists = FindNearestFVG(shift, idmShift + InpRetestWindow, direction, fvgInfo.shift, fvgInfo.low, fvgInfo.high);
            DrawSignalDecorations(shift, direction, 2, poiLow, poiHigh, chochInfo, noBos, idmShift, zoneShift, zoneLow, zoneHigh, fvgInfo, "IDM");
         }
      }

      int ifcShift = -1;
      if(InpShowScheme3 && DetectScheme3(shift, direction, chochInfo, bosInfo, idmShift, zoneShift, ifcShift, zoneLow, zoneHigh))
      {
         PlotSignal(shift, direction, 3);
         if(shift <= InpVisualLookbackBars)
         {
            int activeZoneShift = zoneShift;
            if(ifcShift >= 0)
               activeZoneShift = ifcShift;
            fvgInfo.exists = FindNearestFVG(shift, idmShift + InpRetestWindow, direction, fvgInfo.shift, fvgInfo.low, fvgInfo.high);
            DrawSignalDecorations(shift, direction, 3, poiLow, poiHigh, chochInfo, bosInfo, idmShift, activeZoneShift, zoneLow, zoneHigh, fvgInfo, "IDM");
         }
      }

      if(InpShowScheme4 && DetectScheme4(shift, direction, chochInfo, idmShift, zoneShift, zoneLow, zoneHigh))
      {
         PlotSignal(shift, direction, 4);
         if(shift <= InpVisualLookbackBars)
         {
            StructureBreak noBos;
            noBos.shift = -1;
            noBos.level = 0.0;
            fvgInfo.exists = FindNearestFVG(shift, zoneShift + InpRetestWindow, direction, fvgInfo.shift, fvgInfo.low, fvgInfo.high);
            DrawSignalDecorations(shift, direction, 4, poiLow, poiHigh, chochInfo, noBos, idmShift, zoneShift, zoneLow, zoneHigh, fvgInfo, "LIQ");
         }
      }

      if(InpShowScheme5 && DetectScheme5(shift, direction, chochInfo, idmShift, zoneShift, smtBlockShift, zoneLow, zoneHigh, smtLow, smtHigh))
      {
         PlotSignal(shift, direction, 5);
         if(shift <= InpVisualLookbackBars)
         {
            StructureBreak noBos;
            noBos.shift = -1;
            noBos.level = 0.0;
            fvgInfo.exists = FindNearestFVG(shift, idmShift + InpRetestWindow, direction, fvgInfo.shift, fvgInfo.low, fvgInfo.high);
            DrawSignalDecorations(shift, direction, 5, poiLow, poiHigh, chochInfo, noBos, idmShift, zoneShift, zoneLow, zoneHigh, fvgInfo, "IDM");
            DrawSecondaryBlockHint(shift, 5, smtBlockShift, smtLow, smtHigh, "SMT block");
         }
      }
   }

   return(rates_total);
}
