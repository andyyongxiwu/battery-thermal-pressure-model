function q_vent = compute_q_vent(vent_triggered, params)
    if ~vent_triggered
        q_vent = 0.0;
    else
        m_loss = params.vent.mass_loss_g;
        H_vent = params.vent.enthalpy_J_g;
        q_vent = - m_loss * H_vent;
    end
end
