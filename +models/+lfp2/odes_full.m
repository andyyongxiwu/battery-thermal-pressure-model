function dydt = odes_full(~, y, params)
    T_cell  = y(1);
    a_SEId  = y(2);
    a_AnEle = y(3);
    a_AnO2  = y(4);
    a_Ele   = y(5);
    alpha_dict.SEI_d  = a_SEId;
    alpha_dict.An_Ele = a_AnEle;
    alpha_dict.An_O2  = a_AnO2;
    alpha_dict.Ele    = a_Ele;
    for fn = fieldnames(alpha_dict)'
        name = fn{1};
        a = alpha_dict.(name);
        p = params.reaction_params.(name);
        a = min(max(a, p.alpha_min), p.alpha_max);
        alpha_dict.(name) = a;
    end
    rates = models.lfp2.compute_reaction_rates(alpha_dict, T_cell, params);
    for fn = fieldnames(alpha_dict)'
        name = fn{1};
        a = alpha_dict.(name);
        p = params.reaction_params.(name);
        if a <= p.alpha_min || a >= p.alpha_max
            rates.(name) = 0;
        end
    end
    d_SEId  = -rates.SEI_d;
    d_AnEle = -rates.An_Ele;
    d_AnO2  = rates.An_O2;
    d_Ele   = -rates.Ele;
    q_rxn  = models.lfp2.compute_exothermic_heat(rates, alpha_dict, params);
    q_ext  = models.lfp2.external_heating(T_cell, params);
    q_diss = models.lfp2.compute_q_diss(T_cell, params);
    dm_vap_dt = 0.0;
    q_evap = models.lfp2.compute_q_evap(dm_vap_dt, params);
    dTdt_guess = 0.0;
    q_sp = models.lfp2.compute_q_melt(T_cell, dTdt_guess, params.m_sp, params.T_sp_melt, ...
                          params.b_sp_melt, params.H_sp_melt);
    q_Al = models.lfp2.compute_q_melt(T_cell, dTdt_guess, params.m_Al, params.T_Al_melt, ...
                          params.b_Al_melt, params.H_Al_melt);
    q_melt = q_sp + q_Al;
    q_vent = models.lfp2.compute_q_vent(params.vent_triggered, params);
    Q_total = q_ext + q_rxn + q_diss + q_evap + q_melt + q_vent;
    dTdt = Q_total / (params.m_LIB * params.c_LIB);
    dydt = [
        dTdt;
        d_SEId;
        d_AnEle;
        d_AnO2;
        d_Ele
    ];
end
