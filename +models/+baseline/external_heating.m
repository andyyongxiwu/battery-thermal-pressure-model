function q_ext = external_heating(T_cell, params)
    if T_cell > params.heating.cutoff_K
        q_ext = 0;
    else
        q_ext = params.heating.power_W;
    end
end
