function q_sum = compute_exothermic_heat(rates, alpha_dict, params)
    rM = params.react_mass;
    dH = params.reaction_dH;
    a0 = params.alpha0;
    fieldsR = fieldnames(rates);
    q_sum = 0.0;
    for i = 1:length(fieldsR)
        rxn_name = fieldsR{i};
        rate_val   = rates.(rxn_name);
        alpha_now  = alpha_dict.(rxn_name);
        alpha_init = a0.(rxn_name);
        frac_remain = alpha_now / alpha_init;
        mass_g      = rM.(rxn_name) * frac_remain;
        dHj_g  = dH.(rxn_name);
        q_sum = q_sum + mass_g  * dHj_g * abs(rate_val);
    end
end
