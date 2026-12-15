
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

    ! Declare temperature array and loop counters
    real(real64) :: temperatures(4)
    integer :: i
    integer :: step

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

    ! Define temperature scenarios
    temperatures = [0.0_real64, 10.0_real64, &
                    13.0_real64, 20.0_real64]

    ! Outer loop: temperature scenarios
    do i = 1, size(temperatures)

        temperature = temperatures(i)

        ! Reset carbon stock for each scenario
        carbon = carbon_initial
        time = 0.0_real64

        ! Calculate temperature-dependent decomposition
        decomposition_rate = k_ref * &
            q10 ** ((temperature - temperature_ref) / 10.0_real64)

        ! Inner loop: simulation time steps
        do step = 1, n_steps

            ! Calculate carbon fluxes
            carbon_loss = decomposition_rate * carbon
            net_carbon_change = carbon_input - carbon_loss

            ! Update carbon stock using forward Euler
            carbon = carbon + dt * net_carbon_change

            ! Update simulation time
            time = step * dt

        end do

        ! Recalculate fluxes at the final carbon stock
        carbon_loss = decomposition_rate * carbon
        net_carbon_change = carbon_input - carbon_loss

        ! Report final simulation results
        print *, "Scenario:", i
        print *, "Temperature:", temperature
        print *, "Simulation years:", time
        print *, "Initial carbon stock:", carbon_initial
        print *, "Final carbon stock:", carbon
        print *, "Final annual carbon loss:", carbon_loss
        print *, "Final annual net change:", net_carbon_change
        print *, "----------------------------------------"

    end do

end program soil_carbon
