//+------------------------------------------------------------------+
//| TradeEngine.mqh                                                  |
//| Invio ordini, gestione breakeven, trailing e controllo posizioni.|
//+------------------------------------------------------------------+
#property strict

#include <Trade/Trade.mqh>
#include "Common.mqh"
#include "RiskManager.mqh"

class CTradeEngine
{
private:
   CTrade m_trade;
   string m_symbol;
   long m_magic;
   double m_pip_size;
   int m_slippage_points;
   int m_max_positions;
   bool m_use_breakeven;
   bool m_use_trailing;
   double m_breakeven_pips;
   double m_trailing_start_pips;
   double m_trailing_step_pips;

   // Cancella gli ordini pendenti fratelli quando una strategia a straddle e' gia' entrata.
   void CancelPendingOrdersByPrefix(const string symbol, const string prefix)
   {
      for(int i = OrdersTotal() - 1; i >= 0; i--)
      {
         ulong ticket = OrderGetTicket(i);
         if(ticket == 0 || !OrderSelect(ticket))
            continue;
         if(OrderGetString(ORDER_SYMBOL) != symbol || OrderGetInteger(ORDER_MAGIC) != m_magic)
            continue;

         string comment = OrderGetString(ORDER_COMMENT);
         if(StringFind(comment, prefix) == 0)
            m_trade.OrderDelete(ticket);
      }
   }

public:
   void Configure(const string symbol, const long magic, const double pip_size, const int slippage_points,
                  const int max_positions, const bool use_breakeven, const bool use_trailing,
                  const double breakeven_pips, const double trailing_start_pips, const double trailing_step_pips)
   {
      m_symbol = symbol;
      m_magic = magic;
      m_pip_size = pip_size;
      m_slippage_points = slippage_points;
      m_max_positions = max_positions;
      m_use_breakeven = use_breakeven;
      m_use_trailing = use_trailing;
      m_breakeven_pips = breakeven_pips;
      m_trailing_start_pips = trailing_start_pips;
      m_trailing_step_pips = trailing_step_pips;
      m_trade.SetExpertMagicNumber(m_magic);
      m_trade.SetDeviationInPoints(m_slippage_points);
   }

   bool ExecuteSignal(const STradeSignal &signal, const CRiskManager &risk, const CAccountMonitor &account)
   {
      string symbol = (signal.symbol == "" ? m_symbol : signal.symbol);
      if(CountPositionsByMagic(symbol, m_magic) >= m_max_positions && signal.order_mode == ORDER_MODE_MARKET)
         return false;

      double lots = risk.CalculateLots(symbol, signal.sl_pips, account);
      double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
      double sl = NormalizeSymbolPrice(symbol, signal.stop_loss);
      double tp = NormalizeSymbolPrice(symbol, signal.take_profit);
      string comment = signal.strategy;

      if(signal.order_mode == ORDER_MODE_PENDING_STOP)
      {
         datetime expiration = (signal.expiration_minutes > 0 ? TimeCurrent() + signal.expiration_minutes * 60 : 0);
         if(signal.direction == SIGNAL_BUY)
            return m_trade.BuyStop(lots, NormalizeSymbolPrice(symbol, signal.entry), symbol, sl, tp, ORDER_TIME_SPECIFIED, expiration, comment);
         if(signal.direction == SIGNAL_SELL)
            return m_trade.SellStop(lots, NormalizeSymbolPrice(symbol, signal.entry), symbol, sl, tp, ORDER_TIME_SPECIFIED, expiration, comment);
      }

      if(signal.order_mode == ORDER_MODE_PENDING_LIMIT)
      {
         datetime expiration = (signal.expiration_minutes > 0 ? TimeCurrent() + signal.expiration_minutes * 60 : 0);
         if(signal.direction == SIGNAL_BUY)
            return m_trade.BuyLimit(lots, NormalizeSymbolPrice(symbol, signal.entry), symbol, sl, tp, ORDER_TIME_SPECIFIED, expiration, comment);
         if(signal.direction == SIGNAL_SELL)
            return m_trade.SellLimit(lots, NormalizeSymbolPrice(symbol, signal.entry), symbol, sl, tp, ORDER_TIME_SPECIFIED, expiration, comment);
      }

      if(signal.direction == SIGNAL_BUY)
         return m_trade.Buy(lots, symbol, ask, sl, tp, comment);
      if(signal.direction == SIGNAL_SELL)
         return m_trade.Sell(lots, symbol, bid, sl, tp, comment);

      return false;
   }

   void ManageOpenPositions()
   {
      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         ulong ticket = PositionGetTicket(i);
         if(ticket == 0 || !PositionSelectByTicket(ticket))
            continue;
         if(PositionGetInteger(POSITION_MAGIC) != m_magic)
            continue;

         string symbol = PositionGetString(POSITION_SYMBOL);
         string comment = PositionGetString(POSITION_COMMENT);
         long type = PositionGetInteger(POSITION_TYPE);
         double open = PositionGetDouble(POSITION_PRICE_OPEN);
         double sl = PositionGetDouble(POSITION_SL);
         double tp = PositionGetDouble(POSITION_TP);
         double bid = SymbolInfoDouble(symbol, SYMBOL_BID);
         double ask = SymbolInfoDouble(symbol, SYMBOL_ASK);
         double current = (type == POSITION_TYPE_BUY ? bid : ask);
         double profit_pips = (type == POSITION_TYPE_BUY ? (current - open) : (open - current)) / m_pip_size;
         double new_sl = sl;

         if(m_use_breakeven && profit_pips >= m_breakeven_pips)
         {
            if(type == POSITION_TYPE_BUY && (sl == 0.0 || sl < open))
               new_sl = open;
            if(type == POSITION_TYPE_SELL && (sl == 0.0 || sl > open))
               new_sl = open;
         }

         if(m_use_trailing && profit_pips >= m_trailing_start_pips)
         {
            if(type == POSITION_TYPE_BUY)
               new_sl = MathMax(new_sl, current - PipToPrice(m_trailing_step_pips, m_pip_size));
            if(type == POSITION_TYPE_SELL)
               new_sl = (new_sl == 0.0 ? current + PipToPrice(m_trailing_step_pips, m_pip_size)
                                        : MathMin(new_sl, current + PipToPrice(m_trailing_step_pips, m_pip_size)));
         }

         new_sl = NormalizeSymbolPrice(symbol, new_sl);
         if(new_sl > 0.0 && MathAbs(new_sl - sl) >= SymbolInfoDouble(symbol, SYMBOL_POINT))
            m_trade.PositionModify(ticket, new_sl, tp);

         if(StringFind(comment, "ASIAN_BOX") == 0)
            CancelPendingOrdersByPrefix(symbol, "ASIAN_BOX");
         if(StringFind(comment, "NEWS_SPIKE") == 0)
            CancelPendingOrdersByPrefix(symbol, "NEWS_SPIKE");
      }
   }
};
