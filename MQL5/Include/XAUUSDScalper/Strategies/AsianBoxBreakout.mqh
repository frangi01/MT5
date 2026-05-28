//+------------------------------------------------------------------+
//| AsianBoxBreakout.mqh                                             |
//| Strategia 7: breakout del box asiatico 00:00-08:00 server/GMT.   |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CAsianBoxBreakoutStrategy : public CStrategyBase
{
private:
   int m_last_trade_day;
   int m_pending_phase;
   double m_box_high;
   double m_box_low;

public:
   bool Init(const string symbol, const ENUM_TIMEFRAMES timeframe, const bool enabled, const double pip_size)
   {
      CStrategyBase::Init(symbol, timeframe, enabled, pip_size);
      m_last_trade_day = -1;
      m_pending_phase = 0;
      m_box_high = 0.0;
      m_box_low = 0.0;
      return true;
   }

   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled)
         return false;

      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
      if(dt.hour != 8 || dt.min > 10 || m_last_trade_day == dt.day_of_year)
         return false;

      if(m_pending_phase == 0)
      {
         MqlRates rates[];
         ArraySetAsSeries(rates, true);
         if(CopyRates(m_symbol, PERIOD_M5, 1, 120, rates) < 96)
            return false;

         double high = -DBL_MAX;
         double low = DBL_MAX;
         for(int i = 0; i < ArraySize(rates); i++)
         {
            MqlDateTime bt;
            TimeToStruct(rates[i].time, bt);
            if(bt.hour >= 0 && bt.hour < 8)
            {
               high = MathMax(high, rates[i].high);
               low = MathMin(low, rates[i].low);
            }
         }
         if(high <= low || high == -DBL_MAX || low == DBL_MAX)
            return false;

         m_box_high = high;
         m_box_low = low;
      }

      double range_pips = (m_box_high - m_box_low) / m_pip_size;
      if(range_pips < 20.0 || range_pips > 350.0)
         return false;

      signal.symbol = m_symbol;
      signal.order_mode = ORDER_MODE_PENDING_STOP;
      signal.expiration_minutes = 240;

      if(m_pending_phase == 0)
      {
         signal.strategy = "ASIAN_BOX_BUY";
         signal.direction = SIGNAL_BUY;
         signal.entry = m_box_high + PipToPrice(3.0, m_pip_size);
         signal.stop_loss = m_box_low;
         signal.take_profit = signal.entry + (m_box_high - m_box_low) * 1.2;
         m_pending_phase = 1;
      }
      else
      {
         signal.strategy = "ASIAN_BOX_SELL";
         signal.direction = SIGNAL_SELL;
         signal.entry = m_box_low - PipToPrice(3.0, m_pip_size);
         signal.stop_loss = m_box_high;
         signal.take_profit = signal.entry - (m_box_high - m_box_low) * 1.2;
         m_pending_phase = 0;
         m_last_trade_day = dt.day_of_year;
      }

      signal.sl_pips = MathAbs(signal.entry - signal.stop_loss) / m_pip_size;
      signal.tp_pips = MathAbs(signal.take_profit - signal.entry) / m_pip_size;
      return true;
   }
};
