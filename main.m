disp("Please Select the Experiment:")
disp("1. Nano-Photonics Inversion (Rounded)")
disp("2. Nano-Photonics Integer-Constrained Inversion")
disp("3. Material Selection")
disp("4. Material Selection (Inversison)")
disp("5. Robustness")
disp("6. Softrobot")
disp("7. Contoning Inversion (Rounded)")
disp("8. Contoning Integer-Constrained Inversion")
disp("9. Contoning Integer + Rounded")
disp("10. MILP-NA Combination")
disp("11. 4-Ink Spectral Separation")
disp("12. 44-Ink Spectral Separation")
e = input("Please enter the experiment number:");


switch e
    case 1 % Nano-Photonics Inversion (Rounded)
        run("Nano-Photonics/MILP/bound_tightening_full_parallel.m")
        run("Nano-Photonics/MILP/rounded_inversion_milp.m")
    case 2 % Nano-Photonics Integer-Constrained Inversion
        run("Nano-Photonics/MILP/bound_tightening_full_parallel.m")
        run("Nano-Photonics/MILP/NN_MILP.m")
    case 3 % Material Selection
        run("Inversion_and_selection/bound_tightening_full_parallel.m")
        run("Inversion_and_selection/NN_MILP.m")
    case 4 % Material Selection (Inversison)
        run("Inversion_and_selection/bound_tightening_full_parallel.m")
        run("Inversion_and_selection/NN_MILP_parallel.m")
    case 5 % Robustness
        run("Robustness/bound_tightening_parallel_relu_lays.m")
        run("Robustness/bound_tightening_parallel.m")
        run("Robustness/NN_MILP.m")
        run("Robustness/sample_organizer.m")
        run("Robustness/plot_gen")
    case 6 %Softrobot
        run("Softrobot/bound_tightening_full_parallel.m")
        run("Softrobot/NN_MILP_parallel.m")
    case 7 %Contoning Inversion (Rounded)
        run("Contoning/bound_tightening_full_parallel.m")
        run("Contoning/rounded_inversion_MILP.m")
        run("Contoning/plot_gen.m")
    case 8 %Contoning Integer-Constrained Inversion
        run("Contoning/bound_tightening_full_parallel.m")
        run("Contoning/NN_MILP_integer_optimal.m")
        run("Contoning/plot_gen.m")
    case 9 %Contoning Integer + Rounded
        run("Contoning/bound_tightening_full_parallel.m")
        run("Contoning/rounded_inversion.m")
        run("Contoning/NN_MILP_integer_optimal.m")
        run("Contoning/plot_gen.m")
    case 10 % MILP + NA Combination
        run("MILP_NA_combination/MILP data/bound_tightening_full_parallel.m")
        run("MILP_NA_combination/MILP data/NN_MILP.m")
        run("MILP_NA_combination/MILP data/plot_gen.m")
    case 11 % 4-Ink Spectral Separation
        run("Spectral separation/4-ink-net/MILP/bound_tightening_full_parallel.m")
        run("Spectral separation/4-ink-net/MILP/NN_MILP_parallel.m")
    case 12 % 44-Ink Spectral Separation
        run("Spectral separation/44-ink-net/MILP/bound_tightening_full_parallel.m")
        run("Spectral separation/44-ink-net/MILP/NN_MILP_parallel.m")
end