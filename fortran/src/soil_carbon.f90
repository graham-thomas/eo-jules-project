
program soil_carbon

    use iso_fortran_env, only: real64
    implicit none

    ! Declare carbon variables
    real(real64) :: carbon
    real(real64) :: carbon_input
    real(real64) :: carbon_loss
    real(real64) :: net_carbon_change

    ! Declare decomposition variables
    real(real64) :: k_ref
    real(real64) :: decomposition_rate
    real(real64) :: temperature
    real(real64) :: temperature_ref
    real(real64) :: q10

    ! Declare temperature array and loop counter
    real(real64) :: temperatures(4)
    integer :: i

    ! Assign initial carbon values
    carbon = 5000.0_real64
    carbon_input = 500.0_real64

    ! Assign decomposition parameters
    k_ref = 0.1_real64
    temperature_ref = 10.0_real64
    q10 = 2.0_real64

    ! Define temperature scenarios
    temperatures = [0.0_real64, 10.0_real64, &
                    13.0_real64, 20.0_real64]

    ! Iterate over temperature scenarios
    do i = 1, size(temperatures)

        temperature = temperatures(i)

        ! Calculate temperature-dependent decomposition
        decomposition_rate = k_ref * &
            q10 ** ((temperature - temperature_ref) / 10.0_real64)

        ! Calculate carbon fluxes
        carbon_loss = decomposition_rate * carbon
        net_carbon_change = carbon_input - carbon_loss

        ! Report results
        print *, "Scenario:", i
        print *, "Temperature:", temperature
        print *, "Adjusted decomposition rate:", decomposition_rate
        print *, "Soil carbon stock:", carbon
        print *, "Annual carbon input:", carbon_input
        print *, "Annual carbon loss:", carbon_loss
        print *, "Annual net carbon change:", net_carbon_change
        print *, "----------------------------------------"

    end do

end program soil_carbon
