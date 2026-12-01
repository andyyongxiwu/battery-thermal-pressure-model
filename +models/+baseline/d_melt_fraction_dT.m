function dphi_dT = d_melt_fraction_dT(T, T_melt, b_melt)
    phi_val = models.baseline.melt_fraction(T, T_melt, b_melt);
    dphi_dT = b_melt .* phi_val.*(1.0 - phi_val);
end
