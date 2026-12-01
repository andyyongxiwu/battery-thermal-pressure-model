function [P_in, P_g, P_ele] = compute_internal_pressure(T, alpha_SEId , params)
    alpha_SEI0 = params.alpha0.SEI_d;
    alpha_gas = (alpha_SEI0 - alpha_SEId)/alpha_SEI0;
    m_gas = params.m_gas_SEI0 * alpha_gas;
    n_g   = m_gas / params.Mg_SEI;
    P_g = n_g * params.R_gas * T / params.V_space/1000;
    a = params.A_antoine;
    b = params.B_antoine;
    c = params.C_antoine;
    P_ele =exp(a - b ./ (T+c))/1000;
    P_in = params.P0_init + P_g + P_ele;
end
