function phi = melt_fraction(T, T_melt, b_melt)
    phi = 1.0 ./ (1.0 + exp((T_melt - T).*b_melt));
end
