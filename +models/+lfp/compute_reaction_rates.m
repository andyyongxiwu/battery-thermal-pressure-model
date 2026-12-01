function rates = compute_reaction_rates(alpha_dict, T, params)
    R  = params.R_gas;
    rp = params.reaction_params;
    clamp01 = @(x) min(max(x, 0.0), 1.0);
    function stop = should_stop(T_now, a_now, p)
        stop = (T_now < p.T_trigger) || ...
               (a_now < p.alpha_min) || ...
               (a_now > p.alpha_max);
    end
    function ef = safe_exp(arg)
        ef = exp(max(params.numerics.exp_min, min(params.numerics.exp_max, arg)));
    end
    p = rp.SEI_d;
    a = clamp01(alpha_dict.SEI_d);
    if should_stop(T, a, p) || p.Z==0
        rates.SEI_d = 0;
    else
        rates.SEI_d = p.Z * (a^p.order) * safe_exp(-p.Ea/(R*T));
    end
    p = rp.An_Ele;
    a = clamp01(alpha_dict.An_Ele);
    if should_stop(T, a, p) || p.Z==0
        rates.An_Ele = 0;
    else
        z = params.kinetics.z_reference - a;
        z0 = params.kinetics.z0;
        exp_z = safe_exp(-z / z0);
        rates.An_Ele = p.Z * a * exp_z * safe_exp(-p.Ea/(R*T));
    end
    p = rp.An_O2;
    a = clamp01(alpha_dict.An_O2);
    if should_stop(T, a, p) || p.Z==0
        rates.An_O2 = 0;
    else
        n1 = p.n1;
        n2 = p.n2;
        a_safe = min(max(a, params.numerics.alpha_epsilon), 1-params.numerics.alpha_epsilon);
        rates.An_O2 = p.Z * (a_safe^n1) * ((1 - a_safe)^n2) * safe_exp(-p.Ea/(R*T));
    end
    p = rp.An_B;  a = clamp01(alpha_dict.An_B);
    if should_stop(T, a, p) || p.Z==0, rates.An_B=0;
    else, rates.An_B = p.Z * a * safe_exp(-p.Ea/(R*T)); end
    p = rp.O2_B;  a = clamp01(alpha_dict.O2_B);
    if should_stop(T, a, p) || p.Z==0, rates.O2_B=0;
    else, rates.O2_B = p.Z * (a^p.order) * safe_exp(-p.Ea/(R*T)); end
    p = rp.Cat;   a = clamp01(alpha_dict.Cat);
    if should_stop(T, a, p) || p.Z==0, rates.Cat=0;
    else, rates.Cat = p.Z * (a^p.order) * safe_exp(-p.Ea/(R*T)); end
    p = rp.Ele;
    a = clamp01(alpha_dict.Ele);
    if should_stop(T, a, p) || p.Z==0
        rates.Ele = 0;
    else
        rates.Ele = p.Z * a * safe_exp(-p.Ea/(R*T));
    end
end
