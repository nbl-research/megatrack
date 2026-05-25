function []= TrackvisMatlab (trk)
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
%% visual inspection
    
    [INFO, TRACTS]=NBL_read_trk(trk);

    close all; 
   for i=1:INFO.n_count %Ciclo para percorrer os tractos
       clear V; %Vector onde se armazenam as infos sobre diferenca entre ponto final e inicial do tracto
       for j=1:size(TRACTS{i}) %Ciclo para percorrer, dentro do tracto, todos os pontos
      
       G(j) = TRACTS{i}(j,1); %Info relativa ao eixo x
       H(j) = TRACTS{i}(j,2); %Info relativa ao eixo y
       I(j) = TRACTS{i}(j,3); %Info relativa ao eixo z      
      
       J = G(j)-G(1); %Diferenca entre o ponto da iteracao e o inicial (chegando ao ponto final que e o que interessa) X
       K = H(j)-H(1); %Diferenca entre o ponto da iteracao e o inicial (chegando ao ponto final que e o que interessa) Y
       L = I(j)-I(1); %Diferenca entre o ponto da iteracao e o inicial (chegando ao ponto final que e o que interessa) Z
       
       %Atribuicao a V dos valores obtidos acima
       V(j,1)=J; 
       V(j,2)=K;
       V(j,3)=L;       
       
       %Soma dos valores absolutos para depois fazer percentagem do peso
       %que cada componente tem sobre o vector Final-Inicial
       W(i,j) = abs(V(j,1))+abs(V(j,2))+abs(V(j,3));       
       
       end   
       
       %Sabendo que os codigos de cor RGB sao dados por [a b c]
       %consideramos as percentagens que cada um deles tem sobre o vector
       %Final-Inicial e ficamos com um codigo do genero [0.1 0.2 0.6]
       M = [abs(V(j,1))/W(i,j) abs(V(j,2))/W(i,j) abs(V(j,3))/W(i,j)];
       
       %Plot dos tractos com a info da Cor a ser buscada a M
      plot3(TRACTS{i}(:,1),TRACTS{i}(:,2),TRACTS{i}(:,3),'Color',M);grid on;axis off;

          %plot3(TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(:,1),TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(:,2),TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(:,3),'k');grid on;
   hold on;
   
     
   end
   %quiver3(TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(2:end-1,1),TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(2:end-1,2),TRK.BRC001.BRC001_optic_radiation_L.tract{lev}(2:end-1,3),TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,1),TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,2),TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,3),'r'); grid on;
%    hold off;
%    figure;
%    plot(sqrt((TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,1)).^2+(TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,2)).^2+(TRK.BRC001.BRC001_optic_radiation_L.curv{lev}(:,3)).^2))
%   end

end

