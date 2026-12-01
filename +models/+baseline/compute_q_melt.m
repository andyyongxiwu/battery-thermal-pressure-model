function q_melt = compute_q_melt(T, dTdt, m_i_g, T_i_melt, b_i_melt, H_i_melt)
    dphi = models.baseline.d_melt_fraction_dT(T, T_i_melt, b_i_melt);
    q_melt = - m_i_g * H_i_melt * dphi * dTdt;
end
