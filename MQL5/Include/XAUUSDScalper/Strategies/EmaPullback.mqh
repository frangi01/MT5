//+------------------------------------------------------------------+
//| EmaPullback.mqh                                                  |
//| Strategia 4: micro-ritracciamento su EMA con trend M5.           |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CEmaPullbackStrategy : public CStrategyBase
{
private:
   int m_fast_ema;
   int m_trend_ema;

public:
   bool Init(const string symbol, const ENUM_TIMEFRAMES timeframe, const bool enabled, const double pip_size)
   {
      CStrategyBase::Init(symbol, timeframe, enabled, pip_size);
      m_fast_ema = iMA(symbol, PERIOD_M1, 21, 0, MODE_EMA, PRICE_CLOSE);
      m_trend_ema = iMA(symbol, PERIOD_M5, 50, 0, MODE_EMA, PRICE_CLOSE);
      return (!enabled || (m_fast_ema != INVALID_HANDLE && m_trend_ema != INVALID_HANDLE));
   }

   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, PERIOD_M1, m_last_bar))
         return false;

      double fast[], trend[];
      MqlRates rates[];
      ArraySetAsSeries(fast, true);
      ArraySetAsSeries(trend, true);
      ArraySetAsSeries(rates, true);
      if(CopyBuffer(m_fast_ema, 0, 1, 3, fast) < 3 || CopyBuffer(m_trend_ema, 0, 1, 4, trend) < 4 ||
         CopyRates(m_symbol, PERIOD_M1, 1, 3, rates) < 3)
         return false;

      bool trend_up = trend[0] > trend[3];
      bool trend_down = trend[0] < trend[3];
      bool bullish_reaction = rates[0].close > rates[0].open && rates[0].low <= fast[0];
      bool bearish_reaction = rates[0].close < rates[0].open && rates[0].high >= fast[0];
      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);

      signal.symbol = m_symbol;
      signal.strategy = "EMA_PULLBACK";
      signal.order_mode = ORDER_MODE_MARKET;
      signal.tp_pips = 12.0;

      if(trend_up && bullish_reaction)
      {
         signal.direction = SIGNAL_BUY;
         signal.stop_loss = rates[0].low - PipToPrice(3.0, m_pip_size);
         signal.take_profit = ask + PipToPrice(signal.tp_pips, m_pip_size);
         signal.sl_pips = MathMax(6.0, MathAbs(ask - signal.stop_loss) / m_pip_size);
         return true;
      }

      if(trend_down && bearish_reaction)
      {
         signal.direction = SIGNAL_SELL;
         signal.stop_loss = rates[0].high + PipToPrice(3.0, m_pip_size);
         signal.take_profit = bid - PipToPrice(signal.tp_pips, m_pip_size);
         signal.sl_pips = MathMax(6.0, MathAbs(signal.stop_loss - bid) / m_pip_size);
         return true;
      }

      return false;
   }
};
