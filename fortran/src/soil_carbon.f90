
program soil_carbon

    use iso_fortran_env, only: real64
    implicit none

    ! Declare carbon variables
    real(real64) :: carbon
    real(real64) :: carbon_initial
    real(real64) :: carbon_input
    real(real64) :: carbon_loss
    real(real64) :: net_carbon_change

    ! Declare decomposition variables
    real(real64) :: k_ref
    real(real64) :: decomposition_rate
    real(real64) :: temperature
    real(real64) :: temperature_ref
    real(real64) :: q10

    ! Declare simulation time variables
    real(real64) :: dt
    real(real64) :: time
    real(real64) :: simulation_duration
    integer :: n_steps

    ! Declare analytical validation variables
    real(real64) :: carbon_equilibrium
    real(real64) :: carbon_analytical
    real(real64) :: absolute_error
    real(real64) :: relative_error
    real(real64) :: tolerance

    ! Declare temperature array and loop counters
    real(real64) :: temperatures(4)
    integer :: i
    integer :: step

    ! Declare file unit
    integer :: output_unit

    ! Assign initial carbon values
    carbon_initial = 5000.0_real64
    carbon_input = 500.0_real64

    ! Assign decomposition parameters
    k_ref = 0.1_real64
    temperature_ref = 10.0_real64
    q10 = 2.0_real64

    ! Define simulation time parameters
    dt = 0.1_real64
    simulation_duration = 20.0_real64
    n_steps = nint(simulation_duration / dt)

    ! Define acceptable relative error (%)
    tolerance = 0.1_real64

    ! Define temperature scenarios
    temperatures = [0.0_real64, 10.0_real64, &
                    13.0_real64, 20.0_real64]

    ! Open CSV output file
    open(newunit=output_unit, &
         file="fortran/outputs/soil_carbon.csv", &
         status="replace", action="write")

    ! Write CSV column headers
    write(output_unit, '(A)') &
        "temperature,time,carbon_numerical,carbon_analytical," // &
        "absolute_error,relative_error"

    ! Outer loop: temperature scenarios
    do i = 1, size(temperatures)

        temperature = temperatures(i)
        carbon = carbon_initial

        ! Calculate decomposition rate
        decomposition_rate = k_ref * &
            q10 ** ((temperature - temperature_ref) / 10.0_real64)

        ! Calculate equilibrium carbon stock
        carbon_equilibrium = carbon_input / decomposition_rate

        ! Inner loop: simulation time steps
        do step = 0, n_steps

            time = step * dt

            ! Calculate analytical solution
            carbon_analytical = carbon_equilibrium + &
                (carbon_initial - carbon_equilibrium) * &
                exp(-decomposition_rate * time)

            ! Calculate numerical errors
            absolute_error = abs(carbon - carbon_analytical)

            relative_error = &
                100.0_real64 * absolute_error / carbon_analytical

            ! Write current state to CSV
            write(output_unit, '(F6.2,5(",",F16.8))') &
                temperature, time, carbon, carbon_analytical, &
                absolute_error, relative_error

            ! Update carbon unless at final time step
            if (step < n_steps) then

                carbon_loss = decomposition_rate * carbon
                net_carbon_change = carbon_input - carbon_loss

                carbon = carbon + dt * net_carbon_change

            end if

        end do

        ! Report final simulation results
        print *, "Temperature:", temperature
        print *, "Numerical carbon:", carbon
        print *, "Analytical carbon:", carbon_analytical
        print *, "Absolute error:", absolute_error
        print *, "Relative error (%):", relative_error

        ! Validate numerical accuracy
        if (relative_error <= tolerance) then
            print *, "Validation: PASS"
        else
            print *, "Validation: FAIL"
        end if

        print *, "----------------------------------------"

    end do

    ! Close CSV output file
    close(output_unit)

    print *, "Results saved to fortran/outputs/soil_carbon.csv"

end program soil_carbon
