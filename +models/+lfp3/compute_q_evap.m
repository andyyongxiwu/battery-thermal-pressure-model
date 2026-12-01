function q_out = compute_q_evap(dm_vap_dt, params)
    q_out = - dm_vap_dt * params.H_ele_vap;
end
