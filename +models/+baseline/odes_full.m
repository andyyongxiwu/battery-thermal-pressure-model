function dydt = odes_full(~, y, params)
    T_cell     = y(1);
    a_SEId     = y(2);
    a_AnEle    = y(3);
    a_AnO2     = y(4);
    a_AnB      = y(5);
    a_O2B      = y(6);
    a_Cat      = y(7);
    a_Ele      = y(8);
    alpha_dict.SEI_d  = a_SEId;
    alpha_dict.An_Ele = a_AnEle;
    alpha_dict.An_O2  = a_AnO2;
    alpha_dict.An_B   = a_AnB;
    alpha_dict.O2_B   = a_O2B;
    alpha_dict.Cat    = a_Cat;
    alpha_dict.Ele    = a_Ele;
    rates = models.baseline.compute_reaction_rates(alpha_dict, T_cell, params);
    d_SEId  = - rates.SEI_d;
    d_AnEle = - rates.An_Ele;
    d_AnO2  = - rates.An_O2;
    d_AnB   = - rates.An_B;
    d_O2B   = - rates.O2_B;
    d_Cat   = - rates.Cat;
    d_Ele   = - rates.Ele;
    q_rxn  = models.baseline.compute_exothermic_heat(rates, alpha_dict, params);
    q_ext = models.baseline.external_heating(T_cell, params);
    q_diss = models.baseline.compute_q_diss(T_cell, params);
    dm_vap_dt = 0.0;
    q_evap    = models.baseline.compute_q_evap(dm_vap_dt, params);
    dTdt_guess = 0.0;
    q_sp = models.baseline.compute_q_melt(T_cell, dTdt_guess, params.m_sp, params.T_sp_melt, ...
                          params.b_sp_melt, params.H_sp_melt);
    q_Al = models.baseline.compute_q_melt(T_cell, dTdt_guess, params.m_Al, params.T_Al_melt, ...
                          params.b_Al_melt, params.H_Al_melt);
    q_melt = q_sp + q_Al;
    q_vent = models.baseline.compute_q_vent(params.vent_triggered, params);
    Q_total = q_ext + q_rxn + q_diss + q_evap + q_melt + q_vent;
    dTdt = Q_total/(params.m_LIB * params.c_LIB);
    dydt = [
        dTdt;
        d_SEId;
        d_AnEle;
        d_AnO2;
        d_AnB;
        d_O2B;
        d_Cat;
        d_Ele
    ];
end
