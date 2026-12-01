function q_out = compute_q_diss(T, params)
    q_out = - params.h_c * params.A_cell * (T - params.T_amb);
end
