//+------------------------------------------------------------------+
//| SmartGridHedge.mqh                                               |
//| Strategia 12: grid prudente con hedge, disattivata di default.   |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CSmartGridHedgeStrategy : public CStrategyBase
{
public:
   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar))
         return false;

      int buys = 0, sells = 0;
      double buy_profit = 0.0, sell_profit = 0.0;
      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         ulong ticket = PositionGetTicket(i);
         if(ticket == 0 || !PositionSelectByTicket(ticket))
            continue;
         if(PositionGetString(POSITION_SYMBOL) != m_symbol)
            continue;
         long type = PositionGetInteger(POSITION_TYPE);
         if(type == POSITION_TYPE_BUY)
         {
            buys++;
            buy_profit += PositionGetDouble(POSITION_PROFIT);
         }
         if(type == POSITION_TYPE_SELL)
         {
            sells++;
            sell_profit += PositionGetDouble(POSITION_PROFIT);
         }
      }

      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);
      signal.symbol = m_symbol;
      signal.strategy = "SMART_GRID_HEDGE";
      signal.order_mode = ORDER_MODE_MARKET;
      signal.sl_pips = 80.0;
      signal.tp_pips = 20.0;

      if(buys >= 2 && buy_profit < -25.0 && sells == 0)
      {
         signal.direction = SIGNAL_SELL;
         signal.stop_loss = bid + PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = bid - PipToPrice(signal.tp_pips, m_pip_size);
         return true;
      }

      if(sells >= 2 && sell_profit < -25.0 && buys == 0)
      {
         signal.direction = SIGNAL_BUY;
         signal.stop_loss = ask - PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = ask + PipToPrice(signal.tp_pips, m_pip_size);
         return true;
      }

      return false;
   }
};
