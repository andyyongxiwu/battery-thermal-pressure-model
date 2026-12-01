function rates = compute_reaction_rates(alpha_dict, T, params)
    R = params.R_gas;
    rp = params.reaction_params;
    function stop = should_stop(T_now, alpha_now, p)
        stop = (T_now < p.T_trigger) || ...
               (alpha_now < p.alpha_min) || ...
               (alpha_now > p.alpha_max);
    end
    p = rp.SEI_d;
    a = alpha_dict.SEI_d;
    if should_stop(T, a, p)
        rates.SEI_d = 0;
    else
        rates.SEI_d = -p.Z * (a^p.order) * exp(-p.Ea/(R*T));
    end
    p = rp.An_Ele;
    a = alpha_dict.An_Ele;
    a1 = alpha_dict.SEI_d;
    if should_stop(T, a, p)
        rates.An_Ele = 0;
    else
        z = params.kinetics.z_reference -a1 ;
        z0 = params.kinetics.z0;
        exp_z = exp(-z / z0);
        rates.An_Ele = - p.Z * a * exp_z * exp(-p.Ea/(R*T));
    end
    p = rp.An_O2;
    a = alpha_dict.An_O2;
    if should_stop(T, a, p)
        rates.An_O2 = 0;
    else
        rates.An_O2 = p.Z * a * exp(-p.Ea/(R*T));
    end
    p = rp.An_B;
    a = alpha_dict.An_B;
    if should_stop(T, a, p)
        rates.An_B = 0;
    else
        rates.An_B = -p.Z * a * exp(-p.Ea/(R*T));
    end
    p = rp.O2_B;
    a = alpha_dict.O2_B;
    if should_stop(T, a, p)
        rates.O2_B = 0;
    else
        rates.O2_B = p.Z * (a^p.order) * exp(-p.Ea/(R*T));
    end
    p = rp.Cat;
    a = alpha_dict.Cat;
    if should_stop(T, a, p)
        rates.Cat = 0;
    else
        rates.Cat = p.Z * (a^p.order) * exp(-p.Ea/(R*T));
    end
    p = rp.Ele;
    a = alpha_dict.Ele;
    if should_stop(T, a, p)
        rates.Ele = 0;
    else
        rates.Ele = p.Z * a * (1 - a) * exp(-p.Ea/(R*T));
    end
end
